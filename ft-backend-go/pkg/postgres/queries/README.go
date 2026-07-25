// Package queries holds sqlc query .sql files. These are consumed by sqlc to
// generate compile-time type-safe Go code (see sqlc.yaml at repo root).
//
// Naming convention: <entity>.sql containing:
//
//	-- name: QueryName :one|:many|:exec
package queries
