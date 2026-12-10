package main

import (
	"fmt"
	"log"
	"net/http"
	"os"
	"time"

	"golang.org/x/net/http2"
	"golang.org/x/net/http2/h2c"
)

// version peut etre injectee a la construction (-ldflags "-X main.version=...").
var version = "dev"

func main() {
	mux := http.NewServeMux()
	mux.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintln(w, "ok")
	})
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintf(w, "TP3 supply chain - version %s\n", version)
	})

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	// h2c : HTTP/2 en clair, via golang.org/x/net (dependance du TP).
	srv := &http.Server{
		Addr:              ":" + port,
		Handler:           h2c.NewHandler(mux, &http2.Server{}),
		ReadHeaderTimeout: 5 * time.Second,
	}
	log.Printf("ecoute sur %s", srv.Addr)
	log.Fatal(srv.ListenAndServe())
}
