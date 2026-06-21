package main

import (
	"database/sql"
	"fmt"
	"log"
	"os"
	"server/internal/database"
	"time"
)

func main() {
	fmt.Println("Hello, world!")

	dsn := fmt.Sprintf(
		"host=%s user=%s password=%s dbname=%s port=%s sslmode=%s",
		os.Getenv("DB_HOST"),
		os.Getenv("DB_USER"),
		os.Getenv("DB_PASSWORD"),
		os.Getenv("DB_NAME"),
		os.Getenv("DB_PORT"),
		os.Getenv("DB_SSLMODE"),
	)

	db, err := sql.Open("postgres", dsn)
	if err != nil {
		log.Fatalf("failed to open DB: %v", err)
	}

	db.SetMaxOpenConns(25)
	db.SetMaxIdleConns(25)
	db.SetConnMaxLifetime(5 * time.Minute)

	if err := db.Ping(); err != nil {
		log.Fatalf("cannot reach database: %v", err)
	}

	fmt.Println("Connected to PostgreSQL successfully!")

	if err := database.InitSchema(db); err != nil {
		log.Fatalf("failed to initialize schema: %v", err)
	}

	fmt.Println("Schema initialized successfully")

	defer db.Close()
}
