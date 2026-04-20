package handlers

import (
	"konsulku/config"
	"konsulku/models"
	"konsulku/utils"

	"github.com/gin-gonic/gin"
)

func HandleLogin(c *gin.Context) {
	var input struct {
		Username string `json:"username"`
		Password string `json:"password"`
	}
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(400, gin.H{"error": "Input salah"})
		return
	}
	var user models.User
	if err := config.DB.Where("username = ?", input.Username).First(&user).Error; err != nil {
		c.JSON(401, gin.H{"error": "User tidak ada"})
		return
	}
	// Langsung cek plaintext sesuai isi database contoh
	if input.Password != user.Password {
		c.JSON(401, gin.H{"error": "Password salah"})
		return
	}

	var namaLengkap string
	var noInduk string

	if user.Role == "dosen" {
		type DosenResult struct {
			NamaLengkap string
			Nip         string
		}
		var d DosenResult
		config.DB.Table("dosen").Where("user_id = ?", user.ID).Scan(&d)
		namaLengkap = d.NamaLengkap
		noInduk = d.Nip
	} else if user.Role == "mahasiswa" {
		type MahasiswaResult struct {
			NamaLengkap string
			Nim         string
		}
		var m MahasiswaResult
		config.DB.Table("mahasiswa").Where("user_id = ?", user.ID).Scan(&m)
		namaLengkap = m.NamaLengkap
		noInduk = m.Nim
	}

	token, _ := utils.GenerateToken(user.ID, user.Role)
	c.JSON(200, gin.H{
		"token": token,
		"user": gin.H{
			"id":           user.ID,
			"username":     user.Username,
			"role":         user.Role,
			"nama_lengkap": namaLengkap,
			"no_induk":     noInduk,
		},
	})
}

func HandleRegister(c *gin.Context) {
	var input models.User
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(400, gin.H{"error": err.Error()})
		return
	}
	config.DB.Create(&input)
	c.JSON(201, gin.H{"message": "Berhasil daftar"})
}
