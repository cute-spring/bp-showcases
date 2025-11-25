# Java GitHub App 在 GKE 中集成 Pub/Sub 指南

## 概览
- 目标：在 GKE 上运行 Java GitHub App，使用 Pub/Sub 作为事件管道，构建可扩展、可靠的异步处理体系。
- 适用：Webhook 事件高并发、需要扇出、多消费者、可靠重试与缓冲的场景。

## 为什么用 Pub/Sub
- 解耦与韧性：入口快速应答，复杂处理异步化，不受下游波动影响。
- 可扩展与背压：事件缓冲 + GKE 水平扩展，避免过载。
- 可靠性与重试：至少一次投递，指数退避，无需自造队列机制。
- 扇出与多消费者：多个订阅独立消费，轻松扩展新处理器。
- 局部顺序：按仓库或安装维度设定 `ordering key` 保持顺序。
- 审计与死信队列：失败消息路由到 DLQ，支持回放与恢复。

## 典型架构
- Webhook 入口：`GitHub → Ingress → Java App (GKE)`，验签后将事件发布到 `Pub/Sub Topic`。
- 异步处理：一个或多个 GKE Deployment 订阅处理事件（Push 或 Pull）。
- 扇出：按事件类型或租户拆分订阅，消息属性携带路由信息。
- 可观测性：监控发布延迟、ACK 积压、DLQ 命中等指标。

## 实现清单

### Maven 依赖
```xml
<dependencies>
  <dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
    <version>3.3.4</version>
  </dependency>
  <dependency>
    <groupId>com.google.cloud</groupId>
    <artifactId>google-cloud-pubsub</artifactId>
    <version>1.129.14</version>
  </dependency>
</dependencies>
```

### Webhook 入站发布者（GKE）
```java
import com.google.cloud.pubsub.v1.Publisher;
import com.google.protobuf.ByteString;
import com.google.pubsub.v1.PubsubMessage;
import com.google.pubsub.v1.TopicName;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

@RestController
@RequestMapping("/github")
public class GithubWebhookController {
  private final String projectId = System.getenv("GOOGLE_PROJECT_ID");
  private final String topicId = System.getenv("PUBSUB_TOPIC");
  private final String secret = System.getenv("GITHUB_WEBHOOK_SECRET");

  @PostMapping("/webhook")
  public ResponseEntity<String> webhook(
      @RequestHeader("X-GitHub-Event") String event,
      @RequestHeader("X-GitHub-Delivery") String deliveryId,
      @RequestHeader("X-Hub-Signature-256") String signature,
      @RequestBody byte[] payload) throws Exception {

    if (!verifySignature(signature, payload, secret)) {
      return ResponseEntity.status(401).body("invalid signature");
    }

    TopicName topicName = TopicName.of(projectId, topicId);
    Publisher publisher = null;
    try {
      publisher = Publisher.newBuilder(topicName).build();
      PubsubMessage message = PubsubMessage.newBuilder()
          .setData(ByteString.copyFrom(payload))
          .putAttributes("event", event)
          .putAttributes("deliveryId", deliveryId)
          .putAttributes("contentType", "application/json")
          .build();
      publisher.publish(message).get();
      return ResponseEntity.ok("queued");
    } finally {
      if (publisher != null) publisher.shutdown();
    }
  }

  private boolean verifySignature(String sigHeader, byte[] body, String secret) throws Exception {
    if (sigHeader == null || !sigHeader.startsWith("sha256=")) return false;
    String sigHex = sigHeader.substring("sha256=".length());
    Mac mac = Mac.getInstance("HmacSHA256");
    mac.init(new SecretKeySpec(secret.getBytes(), "HmacSHA256"));
    byte[] expected = mac.doFinal(body);
    String expectedHex = bytesToHex(expected);
    return constantTimeEquals(expectedHex, sigHex);
  }
  private static String bytesToHex(byte[] bytes) {
    StringBuilder sb = new StringBuilder(bytes.length * 2);
    for (byte b : bytes) sb.append(String.format("%02x", b));
    return sb.toString();
  }
  private static boolean constantTimeEquals(String a, String b) {
    if (a.length() != b.length()) return false;
    int r = 0;
    for (int i = 0; i < a.length(); i++) r |= a.charAt(i) ^ b.charAt(i);
    return r == 0;
  }
}
```

### 订阅者（GKE，Pull）
```java
import com.google.api.gax.core.FixedExecutorProvider;
import com.google.api.gax.rpc.ApiService;
import com.google.cloud.pubsub.v1.MessageReceiver;
import com.google.cloud.pubsub.v1.Subscriber;
import com.google.pubsub.v1.ProjectSubscriptionName;
import com.google.pubsub.v1.PubsubMessage;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import java.util.concurrent.Executors;

@Component
public class PubSubSubscriber implements CommandLineRunner {
  @Override
  public void run(String... args) {
    String projectId = System.getenv("GOOGLE_PROJECT_ID");
    String subscriptionId = System.getenv("PUBSUB_SUBSCRIPTION");
    ProjectSubscriptionName subName = ProjectSubscriptionName.of(projectId, subscriptionId);

    MessageReceiver receiver = (message, consumer) -> {
      String event = message.getAttributesOrDefault("event", "unknown");
      String deliveryId = message.getAttributesOrDefault("deliveryId", "n/a");
      byte[] payload = message.getData().toByteArray();
      try {
        consumer.ack();
      } catch (Exception e) {
        consumer.nack();
      }
    };

    Subscriber subscriber = Subscriber.newBuilder(subName, receiver)
        .setExecutorProvider(FixedExecutorProvider.create(Executors.newFixedThreadPool(4)))
        .build();
    subscriber.addListener(new ApiService.Listener() {}, Runnable::run);
    subscriber.startAsync().awaitRunning();
  }
}
```

### GKE 清单（Workload Identity）
```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: github-apps
---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: github-apps-publisher-ksa
  namespace: github-apps
  annotations:
    iam.gke.io/gcp-service-account: github-apps-publisher@<PROJECT_ID>.iam.gserviceaccount.com
---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: github-apps-subscriber-ksa
  namespace: github-apps
  annotations:
    iam.gke.io/gcp-service-account: github-apps-subscriber@<PROJECT_ID>.iam.gserviceaccount.com
---
apiVersion: v1
kind: Service
metadata:
  name: github-webhook
  namespace: github-apps
spec:
  type: ClusterIP
  selector:
    app: github-webhook
  ports:
    - name: http
      port: 80
      targetPort: 8080
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: github-webhook
  namespace: github-apps
spec:
  replicas: 2
  selector:
    matchLabels:
      app: github-webhook
  template:
    metadata:
      labels:
        app: github-webhook
    spec:
      serviceAccountName: github-apps-publisher-ksa
      containers:
        - name: app
          image: <REGISTRY>/<PROJECT_ID>/github-webhook:latest
          ports:
            - containerPort: 8080
          env:
            - name: GOOGLE_PROJECT_ID
              value: "<PROJECT_ID>"
            - name: PUBSUB_TOPIC
              value: "github-events"
            - name: GITHUB_WEBHOOK_SECRET
              valueFrom:
                secretKeyRef:
                  name: github-app-secret
                  key: webhook-secret
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: github-worker
  namespace: github-apps
spec:
  replicas: 2
  selector:
    matchLabels:
      app: github-worker
  template:
    metadata:
      labels:
        app: github-worker
    spec:
      serviceAccountName: github-apps-subscriber-ksa
      containers:
        - name: worker
          image: <REGISTRY>/<PROJECT_ID>/github-worker:latest
          env:
            - name: GOOGLE_PROJECT_ID
              value: "<PROJECT_ID>"
            - name: PUBSUB_SUBSCRIPTION
              value: "github-events-sub"
```

### Workload Identity 绑定
```bash
PROJECT_ID=<your-project>

gcloud iam service-accounts create github-apps-publisher --project $PROJECT_ID
gcloud iam service-accounts create github-apps-subscriber --project $PROJECT_ID

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:github-apps-publisher@${PROJECT_ID}.iam.gserviceaccount.com" \
  --role="roles/pubsub.publisher"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:github-apps-subscriber@${PROJECT_ID}.iam.gserviceaccount.com" \
  --role="roles/pubsub.subscriber"

gcloud iam service-accounts add-iam-policy-binding github-apps-publisher@${PROJECT_ID}.iam.gserviceaccount.com \
  --role roles/iam.workloadIdentityUser \
  --member "serviceAccount:${PROJECT_ID}.svc.id.goog[github-apps/github-apps-publisher-ksa]"

gcloud iam service-accounts add-iam-policy-binding github-apps-subscriber@${PROJECT_ID}.iam.gserviceaccount.com \
  --role roles/iam.workloadIdentityUser \
  --member "serviceAccount:${PROJECT_ID}.svc.id.goog[github-apps/github-apps-subscriber-ksa]"
```

### Pub/Sub 主题与订阅
```bash
gcloud pubsub topics create github-events

gcloud pubsub subscriptions create github-events-sub \
  --topic github-events \
  --enable-message-ordering \
  --message-retention-duration=1200s
```

### Ingress 暴露 Webhook
- 将外部流量路由到 `github-webhook` 服务（`/github/webhook`），配置 TLS 与域名。
- 在 GitHub 设置 Webhook URL，选择所需事件类型。

## 关键实践
- 幂等：按 `X-GitHub-Delivery` 去重，避免重复处理。
- 快速返回：入口只做验签+发布，复杂处理在订阅端。
- 安全：启用 Workload Identity，避免服务账号密钥文件。
- 监控：ACK 延迟、订阅积压、发布失败率、DLQ 命中等。

## Java 版本与 Builder 提示
- 基础 OS 由 Builder/Stack 决定；JDK/JRE 版本由 Buildpack 层控制。
- 示例（Paketo）：`pack build my-java-app --builder paketobuildpacks/builder-jammy --env BP_JVM_VERSION=21`。