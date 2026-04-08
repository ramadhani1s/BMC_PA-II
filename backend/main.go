package main

import (
	"bmc_backend/config"
	"database/sql"
	"github.com/gin-gonic/gin"
	"log"
)

func main() {
	r := gin.Default()
	db := config.ConnectDB()

	// ================= REGISTER (Siswa Only - Pending) =================
	r.POST("/api/register", func(c *gin.Context) {
		var input struct {
			Nama     string `json:"nama" binding:"required"`
			Email    string `json:"email" binding:"required,email"`
			Password string `json:"password" binding:"required"`
		}

		if err := c.ShouldBindJSON(&input); err != nil {
			c.JSON(400, gin.H{"error": err.Error()})
			return
		}

		_, err := db.Exec(
			`INSERT INTO users (id_role, nama, email, password, status) 
			 VALUES ($1, $2, $3, $4, $5)`,
			3, // 3 = siswa
			input.Nama,
			input.Email,
			input.Password,
			"pending",
		)

		if err != nil {
			log.Printf("Register error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal mendaftar. Email mungkin sudah digunakan."})
			return
		}

		c.JSON(200, gin.H{
			"message": "Register berhasil, tunggu verifikasi admin",
		})
	})

	// ================= ADD MENTOR (KHUSUS ADMIN) =================
	r.POST("/api/mentors", func(c *gin.Context) {
		var input struct {
			Nama     string `json:"nama" binding:"required"`
			Email    string `json:"email" binding:"required,email"`
			Password string `json:"password" binding:"required"`
			Subject  string `json:"subject" binding:"required"`
		}

		if err := c.ShouldBindJSON(&input); err != nil {
			c.JSON(400, gin.H{"error": err.Error()})
			return
		}

		_, err := db.Exec(
			`INSERT INTO users (id_role, nama, email, password, status, subject) 
			 VALUES ($1, $2, $3, $4, $5, $6)`,
			2, // 2 = mentor
			input.Nama,
			input.Email,
			input.Password,
			"active", // langsung active
			input.Subject,
		)

		if err != nil {
			log.Printf("Add mentor error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal menambahkan mentor. Email mungkin sudah digunakan."})
			return
		}

		c.JSON(200, gin.H{"message": "Mentor berhasil ditambahkan dan langsung aktif"})
	})

	// ================= LOGIN =================
	r.POST("/api/login", func(c *gin.Context) {
		var input struct {
			Email    string `json:"email" binding:"required,email"`
			Password string `json:"password" binding:"required"`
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
			IdRole int
		}

		err := db.QueryRow(`
			SELECT u.id, u.nama, u.email, u.password, r.name, u.status, u.id_role
			FROM users u 
			JOIN roles r ON u.id_role = r.id 
			WHERE u.email = $1`,
			input.Email,
		).Scan(&user.Id, &user.Nama, &user.Email, &user.Pass, &user.Role, &user.Status, &user.IdRole)

		if err != nil {
			if err == sql.ErrNoRows {
				c.JSON(401, gin.H{"error": "Email tidak ditemukan"})
			} else {
				c.JSON(500, gin.H{"error": "Terjadi kesalahan server"})
			}
			return
		}

		if user.Pass != input.Password {
			c.JSON(401, gin.H{"error": "Password salah"})
			return
		}

		// Block login untuk admin dan mentor jika pending/rejected
		if user.Role != "siswa" {
			if user.Status == "pending" {
				c.JSON(403, gin.H{"error": "Akun belum diverifikasi admin"})
				return
			}

			if user.Status == "rejected" {
				c.JSON(403, gin.H{"error": "Akun telah ditolak"})
				return
			}
		}

		// Untuk siswa: boleh login tapi akan di-check status di frontend
		c.JSON(200, gin.H{
			"success": true,
			"message": "Login berhasil",
			"nama":    user.Nama,
			"role":    user.Role,
			"status":  user.Status,
			"id":      user.Id,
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
		_, err := db.Exec("UPDATE users SET status = 'active' WHERE id = $1", id)
		if err != nil {
			c.JSON(500, gin.H{"error": err.Error()})
			return
		}
		c.JSON(200, gin.H{"message": "User berhasil di-approve"})
	})

	// ================= REJECT USER =================
	r.PUT("/api/users/reject/:id", func(c *gin.Context) {
		id := c.Param("id")
		_, err := db.Exec("UPDATE users SET status = 'rejected' WHERE id = $1", id)
		if err != nil {
			c.JSON(500, gin.H{"error": err.Error()})
			return
		}
		c.JSON(200, gin.H{"message": "User ditolak"})
	})

	// ================= CHECK USER STATUS =================
	r.POST("/api/check-status", func(c *gin.Context) {
		var input struct {
			Email string `json:"email" binding:"required,email"`
		}

		if err := c.ShouldBindJSON(&input); err != nil {
			c.JSON(400, gin.H{"error": err.Error()})
			return
		}

		var status string
		err := db.QueryRow("SELECT status FROM users WHERE email = $1", input.Email).Scan(&status)
		if err != nil {
			if err == sql.ErrNoRows {
				c.JSON(404, gin.H{"error": "User tidak ditemukan"})
			} else {
				c.JSON(500, gin.H{"error": err.Error()})
			}
			return
		}

		c.JSON(200, gin.H{"status": status})
	})

	// ================= PAYMENT ENDPOINTS =================

	// 1. Generate VA Number
	r.POST("/api/generate-va", GenerateVAHandler(db))

	// 2. Check Payment Status
	r.GET("/api/payment-status/:user_id", PaymentStatusHandler(db))

	// 3. Get Pending Payments (untuk Admin)
	r.GET("/api/pending-payments", PendingPaymentsHandler(db))

	// 4. Complete Payment (Admin verify dan set user active)
	r.PUT("/api/complete-payment/:user_id", CompletePaymentHandler(db))

	// 5. Send Manual Notification (kalau ada yang gagal)
	r.POST("/api/send-notification", SendNotificationHandler(db))

	log.Println("🚀 Server berjalan di port :8080")
	log.Println("📦 Payment endpoints aktif")
	log.Println("💬 WhatsApp integration: " + getWhatsAppStatus())
	r.Run(":8080")
}

func getWhatsAppStatus() string {
	if TWILIO_ACCOUNT_SID != "" {
		return "✓ Twilio configured"
	}
	return "⚠ Test mode (no WhatsApp sending)"
}