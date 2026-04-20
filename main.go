package main

import (
	"fmt"
	"konsulku/config"
	"konsulku/handlers"
	"konsulku/middlewares"

	"github.com/gin-gonic/gin"
)

func main() {
	config.ConnectDatabase()

	r := gin.Default()
	r.Use(middlewares.CORSMiddleware())

	r.POST("/login", handlers.HandleLogin)
	r.POST("/register", handlers.HandleRegister)

	authorized := r.Group("/api")
	authorized.Use(middlewares.AuthMiddleware())
	{
		authorized.GET("/profile", handlers.HandleProfile)
		
		// Appointment
		authorized.POST("/appointment", handlers.HandleCreateAppointment)
		authorized.GET("/appointment", handlers.HandleGetAppointments)
		authorized.PUT("/appointment/:id/reject", handlers.HandleRejectAppointment)
		
		// Chat
		authorized.POST("/chat", handlers.HandleSendMessage)
		authorized.GET("/chat/:target_id", handlers.HandleGetMessages)
		
		// Notification
		authorized.GET("/notification", handlers.HandleGetNotifications)
	}

	fmt.Println("Server KonsulKu Jalan di :8081")
	r.Run(":8081")
}
