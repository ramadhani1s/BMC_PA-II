package main

import (
	"bmc_backend/config"
	"net/http"

	"github.com/gin-gonic/gin"
)

func main() {
	r := gin.Default()

	db := config.ConnectDB()

	r.GET("/api/mentors", func(c *gin.Context) {

		rows, err := db.Query("SELECT id, name, subject FROM mentors")
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
			return
		}
		defer rows.Close()

		var mentors []gin.H

		for rows.Next() {
			var id int
			var name, subject string

			rows.Scan(&id, &name, &subject)

			mentors = append(mentors, gin.H{
				"id":      id,
				"name":    name,
				"subject": subject,
			})
		}

		c.JSON(http.StatusOK, mentors)
	})

	r.Run(":8080")
}
