package handlers

import (
	"konsulku/config"
	"konsulku/models"

	"github.com/gin-gonic/gin"
)

func HandleProfile(c *gin.Context) {
	userID := c.MustGet("user_id").(float64)
	role := c.MustGet("role").(string)
	if role == "mahasiswa" {
		var mhs models.Mahasiswa
		config.DB.Preload("User").Where("user_id = ?", userID).First(&mhs)
		c.JSON(200, mhs)
	} else {
		var dsn models.Dosen
		config.DB.Preload("User").Where("user_id = ?", userID).First(&dsn)
		c.JSON(200, dsn)
	}
}
