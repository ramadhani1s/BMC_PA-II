package config

import (
	"database/sql"
	"log"

	_ "github.com/lib/pq"
)

func ConnectDB() *sql.DB {
    connStr := "host=localhost user=postgres password=yohana dbname=bmc_db sslmode=disable"

    db, err := sql.Open("postgres", connStr)
    if err != nil {
        log.Fatal("Gagal membuka koneksi:", err)
    }

    // TEST KONEKSI
    err = db.Ping()
    if err != nil {
        log.Fatal("Gagal connect ke PostgreSQL:", err)
    }

    log.Println("✅ Berhasil terhubung ke database bmc_db")
    return db
}