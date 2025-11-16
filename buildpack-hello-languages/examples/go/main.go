package main

import (
	"fmt"
	"net/http"
	"os"
	"runtime"
	"time"
	"github.com/gin-gonic/gin"
)

func main() {
	router := gin.Default()

	router.GET("/", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"message":   "Hello from Go Buildpack Demo!",
			"language":  "Go",
			"runtime":   "Go",
			"version":   runtime.Version(),
			"timestamp": time.Now().Format(time.RFC3339),
		})
	})

	router.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"status":    "healthy",
			"goroutines": runtime.NumGoroutine(),
			"os":        runtime.GOOS,
		})
	})

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	fmt.Printf("Go server running on port %s\n", port)
	fmt.Println("Buildpack detection: ✅ Go detected")
	fmt.Println("Dependencies installed: ✅ Go modules")

	router.Run(":" + port)
}