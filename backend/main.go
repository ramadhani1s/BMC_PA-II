package main

import (
	"bmc_backend/config"
	

	"github.com/gin-gonic/gin"
)

func main() {
	r := gin.Default()

	db := config.ConnectDB()


	r.Run(":8080")

	r.POST("/api/register", func(c *gin.Context) {

	var input struct {
		Nama     string `json:"nama"`
		Email    string `json:"email"`
		Password string `json:"password"`
		IdRole   int    `json:"id_role"`
	}

	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(400, gin.H{"error": err.Error()})
		return
	}

	_, err := db.Exec(
		"INSERT INTO users (id_role, nama, email, password) VALUES ($1, $2, $3, $4)",
		input.IdRole, input.Nama, input.Email, input.Password,
	)

	if err != nil {
		c.JSON(500, gin.H{"error": err.Error()})
		return
	}

	c.JSON(200, gin.H{"message": "Register berhasil"})
})

r.POST("/api/login", func(c *gin.Context) {

	var input struct {
		Email    string `json:"email"`
		Password string `json:"password"`
	}

	var user struct {
		Id    int
		Nama  string
		Email string
		Role  string
		Pass  string
	}

	err := db.QueryRow(`
		SELECT u.id, u.nama, u.email, u.password, r.name
		FROM users u
		JOIN roles r ON u.id_role = r.id
		WHERE u.email = $1
	`, input.Email).Scan(&user.Id, &user.Nama, &user.Email, &user.Pass, &user.Role)

	if err != nil || user.Pass != input.Password {
		c.JSON(401, gin.H{"error": "Login gagal"})
		return
	}

	c.JSON(200, gin.H{
		"message": "Login berhasil",
		"nama":    user.Nama,
		"role":    user.Role,
	})
})
}
