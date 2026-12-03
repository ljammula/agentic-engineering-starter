.PHONY: verify api-verify web-verify contract run

# The app's own checks: Go format, vet and tests; TypeScript typecheck and tests.
verify: api-verify web-verify

api-verify:
	cd api && test -z "$$(gofmt -l .)" || { gofmt -l .; echo "gofmt: files above need formatting"; exit 1; }
	cd api && go vet ./...
	cd api && go test ./...

web-verify:
	cd web && yarn -s tsc --noEmit --skipLibCheck -p .
	cd web && yarn -s jest --silent --coverage=false

# The RealWorld API contract (spec/openapi.yml), checked by its Hurl suite against a fresh server.
contract:
	sh spec/run-contract.sh

# Start the API on :8080 with a throwaway database.
run:
	cd api && DB_PATH=$$(mktemp -d)/app.db go run .
