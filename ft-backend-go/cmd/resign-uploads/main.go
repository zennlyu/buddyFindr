// Command resign-uploads signs a newline-separated list of stored /uploads paths.
//
// SEC-07 backfill flow:
//
//	psql ... -At -c 'SELECT avt FROM users UNION ALL ...' \
//	  | resign-uploads -secret "$UPLOAD_URL_SECRET" > signed.txt
//
// The command never touches the database; the operator applies the mapping with
// the SQL in docs/UPLOAD_BACKFILL.md.
package main

import (
	"bufio"
	"flag"
	"fmt"
	"os"
	"strings"
	"time"

	"github.com/FurTrax/ft-backend-go/internal/uploadresign"
)

func main() {
	secret := flag.String("secret", os.Getenv("UPLOAD_URL_SECRET"), "HMAC secret (defaults to UPLOAD_URL_SECRET)")
	ttl := flag.Duration("ttl", 0, "optional URL lifetime; 0 = stable capability URL")
	flag.Parse()
	if *secret == "" {
		fmt.Fprintln(os.Stderr, "resign-uploads: -secret or UPLOAD_URL_SECRET is required")
		os.Exit(2)
	}
	sc := bufio.NewScanner(os.Stdin)
	sc.Buffer(make([]byte, 0, 64*1024), 4*1024*1024)
	w := bufio.NewWriter(os.Stdout)
	defer w.Flush()
	now := time.Now()
	for sc.Scan() {
		line := strings.TrimSpace(sc.Text())
		if line == "" {
			continue
		}
		fmt.Fprintln(w, uploadresign.Sign(line, *secret, *ttl, now))
	}
	if err := sc.Err(); err != nil {
		fmt.Fprintln(os.Stderr, "resign-uploads:", err)
		os.Exit(1)
	}
}
