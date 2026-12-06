package api

import (
	"net/http"
	"os"
	"regexp"
	"sort"
	"strings"
	"testing"

	"github.com/go-chi/chi/v5"
	"gopkg.in/yaml.v3"
)

// knownSpecOnly lists operations present in api/openapi.yaml but not wired in
// the Go router. Each entry must carry the task-pool id that will resolve it;
// the list is a ratchet — removing an entry requires the diff to shrink.
var knownSpecOnly = map[string]string{}

// knownCodeOnly lists live routes missing from the contract.
var knownCodeOnly = map[string]string{}

var pathParam = regexp.MustCompile(`\{[^}]+\}`)

func normalizeRoute(p string) string { return pathParam.ReplaceAllString(p, "{}") }

func specOperations(t *testing.T) map[string]bool {
	t.Helper()
	raw, err := os.ReadFile("../../../api/openapi.yaml")
	if err != nil {
		t.Fatalf("read openapi.yaml: %v", err)
	}
	var doc struct {
		Paths map[string]map[string]yaml.Node `yaml:"paths"`
	}
	if err := yaml.Unmarshal(raw, &doc); err != nil {
		t.Fatalf("parse openapi.yaml: %v", err)
	}
	ops := map[string]bool{}
	for path, item := range doc.Paths {
		if !strings.HasPrefix(path, "/v1/") && path != "/healthz" && path != "/readyz" {
			continue // /uploads/* is a static-file mount, not an API operation
		}
		for method := range item {
			switch strings.ToUpper(method) {
			case "GET", "POST", "PUT", "DELETE", "PATCH":
				ops[strings.ToUpper(method)+" "+normalizeRoute(path)] = true
			}
		}
	}
	return ops
}

// TestRouteContractParity fails when the live router and the OpenAPI contract
// disagree in a way that is not already documented in the task pool. This is
// DELIBERATELY a ratchet: fix drift by editing the spec/code AND the allowlist.
func TestRouteContractParity(t *testing.T) {
	h := New(t)
	defer h.Close()

	code := map[string]bool{}
	if err := chi.Walk(h.Router, func(method, route string, _ http.Handler, _ ...func(http.Handler) http.Handler) error {
		isProbed := route == "/healthz" || route == "/readyz"
		if (strings.HasPrefix(route, "/v1/") || isProbed) && method != http.MethodOptions && method != http.MethodHead {
			code[method+" "+normalizeRoute(route)] = true
		}
		return nil
	}); err != nil {
		t.Fatalf("walk router: %v", err)
	}
	spec := specOperations(t)

	var unexpected []string
	for op := range spec {
		if !code[op] {
			if _, known := knownSpecOnly[op]; !known {
				unexpected = append(unexpected, "spec-only: "+op)
			}
		}
	}
	for op := range code {
		if !spec[op] {
			if _, known := knownCodeOnly[op]; !known {
				unexpected = append(unexpected, "code-only: "+op)
			}
		}
	}
	// The allowlist must not outlive the drift it documents.
	for op := range knownSpecOnly {
		if code[op] {
			unexpected = append(unexpected, "stale allowlist (spec-only now implemented): "+op)
		}
	}
	for op := range knownCodeOnly {
		if spec[op] {
			unexpected = append(unexpected, "stale allowlist (code-only now documented): "+op)
		}
	}
	sort.Strings(unexpected)
	if len(unexpected) > 0 {
		t.Fatalf("OpenAPI/routes drift:\n  %s\n\nUpdate both the contract and the router in the same change; "+
			"if deferring, add an explicit task-pool entry to the allowlist.", strings.Join(unexpected, "\n  "))
	}
}
