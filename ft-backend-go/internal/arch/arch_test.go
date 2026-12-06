// Package arch contains executable architecture rules. Each test encodes a
// boundary that was violated at least once; failing here means a change would
// re-introduce that class of coupling.
package arch

import (
	"go/parser"
	"go/token"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"testing"
)

const modulePath = "github.com/FurTrax/ft-backend-go"

// sharedKernel lists internal packages any domain may import.
var sharedKernel = map[string]bool{"secpass": true}

// compositionRoot may import every domain; it is the only such package.
var compositionRoot = "internal/app"

type fileImports struct {
	path    string // repo-relative, slash-separated
	pkgDir  string // e.g. internal/pet
	imports []string
}

func parseRepo(t *testing.T) []fileImports {
	t.Helper()
	root := "../.."
	var out []fileImports
	for _, top := range []string{"internal", "pkg", "cmd"} {
		err := filepath.Walk(filepath.Join(root, top), func(path string, info os.FileInfo, err error) error {
			if err != nil {
				return err
			}
			if info.IsDir() || !strings.HasSuffix(path, ".go") {
				return nil
			}
			fset := token.NewFileSet()
			f, err := parser.ParseFile(fset, path, nil, parser.ImportsOnly)
			if err != nil {
				return err
			}
			rel, err := filepath.Rel(root, path)
			if err != nil {
				return err
			}
			rel = filepath.ToSlash(rel)
			dir := filepath.ToSlash(filepath.Dir(rel))
			var imps []string
			for _, spec := range f.Imports {
				p, err := strconv.Unquote(spec.Path.Value)
				if err != nil {
					return err
				}
				imps = append(imps, p)
			}
			out = append(out, fileImports{path: rel, pkgDir: dir, imports: imps})
			return nil
		})
		if err != nil {
			t.Fatalf("walk %s: %v", top, err)
		}
	}
	return out
}

func TestDomainImportsStayWithinTheirBoundary(t *testing.T) {
	for _, f := range parseRepo(t) {
		if !strings.HasPrefix(f.pkgDir, "internal/") || f.pkgDir == compositionRoot {
			continue
		}
		parts := strings.Split(f.pkgDir, "/")
		if len(parts) < 2 {
			continue
		}
		own := parts[1]
		for _, imp := range f.imports {
			rel := strings.TrimPrefix(imp, modulePath+"/")
			if !strings.HasPrefix(rel, "internal/") {
				continue
			}
			other := strings.Split(rel, "/")[1]
			if other == own || sharedKernel[other] {
				continue
			}
			t.Errorf("%s: domain %q must not import domain %q (allowed: same package, shared kernel %v)",
				f.path, own, other, keys(sharedKernel))
		}
	}
}

func TestInfrastructureDoesNotImportDomains(t *testing.T) {
	for _, f := range parseRepo(t) {
		if !strings.HasPrefix(f.pkgDir, "pkg/") {
			continue
		}
		for _, imp := range f.imports {
			if strings.HasPrefix(strings.TrimPrefix(imp, modulePath+"/"), "internal/") {
				t.Errorf("%s: pkg/ must not import internal/ (%s)", f.path, imp)
			}
		}
	}
}

func TestRepositoriesDoNotKnowHTTP(t *testing.T) {
	for _, f := range parseRepo(t) {
		base := filepath.Base(f.path)
		if !strings.HasPrefix(f.pkgDir, "internal/") || !strings.HasPrefix(base, "repo") || !strings.HasSuffix(base, ".go") {
			continue
		}
		for _, imp := range f.imports {
			if strings.HasSuffix(imp, "/pkg/httpserver") {
				t.Errorf("%s: repository files must not depend on the HTTP layer", f.path)
			}
		}
	}
}

func TestHandlersDoNotUseTheDatabaseDirectly(t *testing.T) {
	for _, f := range parseRepo(t) {
		if !strings.HasPrefix(f.pkgDir, "internal/") || filepath.Base(f.path) != "handler.go" {
			continue
		}
		for _, imp := range f.imports {
			if strings.Contains(imp, "jackc/pgx") {
				t.Errorf("%s: handlers must go through a service, not pgx directly", f.path)
			}
		}
	}
}

func keys(m map[string]bool) []string {
	out := make([]string, 0, len(m))
	for k := range m {
		out = append(out, k)
	}
	return out
}
