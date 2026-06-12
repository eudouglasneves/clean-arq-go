# Stage 1: Build the Go binary
FROM golang:alpine AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o ordersystem ./cmd/ordersystem

# Stage 2: Run the binary
FROM alpine:latest
WORKDIR /app
COPY --from=builder /app/ordersystem .
COPY --from=builder /app/cmd/ordersystem/.env .
COPY --from=builder /app/sql/migrations ./sql/migrations
EXPOSE 8000 50051 8080
CMD ["./ordersystem"]
