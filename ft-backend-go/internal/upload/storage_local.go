package upload

import (
	"context"
	"fmt"
	"io"
	"os"
	"path/filepath"

	"log/slog"
)

// LocalDiskStorage implements Storage over the local filesystem.
type LocalDiskStorage struct {
	rootDir string
	logger  *slog.Logger
}

// NewLocalDiskStorage returns a Storage backed by local disk.
// rootDir should be the absolute or relative uploads directory (e.g. ./uploads).
func NewLocalDiskStorage(rootDir string, logger *slog.Logger) *LocalDiskStorage {
	return &LocalDiskStorage{rootDir: rootDir, logger: logger}
}

// Save writes content to rootDir/subDir/filename and returns the path
// RELATIVE to rootDir (i.e. "<subDir>/<filename>"). The service layer is
// responsible for turning this into the public web path (e.g.
// /uploads/<subDir>/<filename>). Keeping the storage layer root-relative
// means the same path works whether rootDir is "./uploads" or "/var/uploads".
func (l *LocalDiskStorage) Save(ctx context.Context, subDir, filename string, r io.Reader) (string, error) {
	// Safe join (no path traversal): clean each component.
	subDir = filepath.Clean(subDir)
	filename = filepath.Clean(filename)
	// Reject any absolute or parent-traversal components.
	if filepath.IsAbs(subDir) || filepath.IsAbs(filename) {
		return "", fmt.Errorf("invalid path component")
	}
	if containsDotDot(subDir) || containsDotDot(filename) {
		return "", fmt.Errorf("invalid path component")
	}

	dir := filepath.Join(l.rootDir, subDir)
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return "", fmt.Errorf("mkdir: %w", err)
	}
	full := filepath.Join(dir, filename)

	f, err := os.Create(full)
	if err != nil {
		return "", fmt.Errorf("create file: %w", err)
	}
	defer f.Close()

	if _, err := io.Copy(f, r); err != nil {
		return "", fmt.Errorf("write file: %w", err)
	}
	// Return the path relative to rootDir so the service can compose a
	// portable web path independent of where rootDir lives on disk.
	return filepath.Join(subDir, filename), nil
}

// Delete removes the file at the given root-relative path.
func (l *LocalDiskStorage) Delete(ctx context.Context, relPath string) error {
	relPath = filepath.Clean(relPath)
	if filepath.IsAbs(relPath) || containsDotDot(relPath) {
		return fmt.Errorf("invalid path component")
	}
	full := filepath.Join(l.rootDir, relPath)
	if err := os.Remove(full); err != nil && !os.IsNotExist(err) {
		return err
	}
	return nil
}

// containsDotDot reports whether p contains "..".
func containsDotDot(p string) bool {
	for p != "" {
		part := filepath.Base(p)
		if part == ".." {
			return true
		}
		parent := filepath.Dir(p)
		if parent == p {
			break
		}
		p = parent
	}
	return false
}
