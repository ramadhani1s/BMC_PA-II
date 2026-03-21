package main

import (
	"bmc_backend/config"

	"github.com/gin-gonic/gin"
)

func main() {

	r := gin.Default()
	db := config.ConnectDB()

	// ================= REGISTER =================
	r.POST("/api/register", func(c *gin.Context) {

		var input struct {
			Nama     string `json:"nama"`
			Email    string `json:"email"`
			Password string `json:"password"`
		}

		if err := c.ShouldBindJSON(&input); err != nil {
			c.JSON(400, gin.H{"error": err.Error()})
			return
		}

		_, err := db.Exec(
			"INSERT INTO users (id_role, nama, email, password, status) VALUES ($1, $2, $3, $4, $5)",
			3, input.Nama, input.Email, input.Password, "pending",
		)

		if err != nil {
			c.JSON(500, gin.H{"error": err.Error()})
			return
		}

		c.JSON(200, gin.H{
			"message": "Register berhasil, tunggu verifikasi admin",
		})
	})

	// ================= LOGIN =================
	r.POST("/api/login", func(c *gin.Context) {

		var input struct {
			Email    string `json:"email"`
			Password string `json:"password"`
		}

		if err := c.ShouldBindJSON(&input); err != nil {
			c.JSON(400, gin.H{"error": err.Error()})
			return
		}

		var user struct {
			Id     int
			Nama   string
			Email  string
			Pass   string
			Role   string
			Status string
		}

		err := db.QueryRow(`
			SELECT u.id, u.nama, u.email, u.password, r.name, u.status
			FROM users u
			JOIN roles r ON u.id_role = r.id
			WHERE u.email = $1
		`, input.Email).Scan(
			&user.Id,
			&user.Nama,
			&user.Email,
			&user.Pass,
			&user.Role,
			&user.Status,
		)

		if err != nil {
			c.JSON(401, gin.H{"error": "Email tidak ditemukan"})
			return
		}

		if user.Pass != input.Password {
			c.JSON(401, gin.H{"error": "Password salah"})
			return
		}

		if user.Status == "pending" {
			c.JSON(403, gin.H{"error": "Akun belum diverifikasi"})
			return
		}

		if user.Status == "rejected" {
			c.JSON(403, gin.H{"error": "Akun ditolak"})
			return
		}

		c.JSON(200, gin.H{
			"message": "Login berhasil",
			"nama":    user.Nama,
			"role":    user.Role,
		})
	})

	// ================= GET USERS PENDING =================
	r.GET("/api/users/pending", func(c *gin.Context) {

		rows, err := db.Query(`
			SELECT id, nama, email
			FROM users
			WHERE status = 'pending'
		`)

		if err != nil {
			c.JSON(500, gin.H{"error": err.Error()})
			return
		}

		defer rows.Close()

		var users []gin.H

		for rows.Next() {
			var id int
			var nama, email string

			rows.Scan(&id, &nama, &email)

			users = append(users, gin.H{
				"id":    id,
				"nama":  nama,
				"email": email,
			})
		}

		c.JSON(200, users)
	})

	// ================= APPROVE USER =================
	r.PUT("/api/users/approve/:id", func(c *gin.Context) {

		id := c.Param("id")

		_, err := db.Exec(
			"UPDATE users SET status = 'active' WHERE id = $1",
			id,
		)

		if err != nil {
			c.JSON(500, gin.H{"error": err.Error()})
			return
		}

		c.JSON(200, gin.H{"message": "User di-approve"})
	})

	// ================= REJECT USER =================
	r.PUT("/api/users/reject/:id", func(c *gin.Context) {

		id := c.Param("id")

		_, err := db.Exec(
			"UPDATE users SET status = 'rejected' WHERE id = $1",
			id,
		)

		if err != nil {
			c.JSON(500, gin.H{"error": err.Error()})
			return
		}

		c.JSON(200, gin.H{"message": "User ditolak"})
	})

	r.Run(":8080")
}
