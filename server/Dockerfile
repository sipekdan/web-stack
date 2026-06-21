FROM golang:1.24-alpine AS base
WORKDIR /app
COPY go.mod go.sum* ./
RUN go mod download

FROM base AS dev
COPY . .
CMD ["go", "run", "main.go"]

FROM base AS builder
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /main main.go

FROM alpine:latest AS prod
RUN apk add --no-cache ca-certificates

WORKDIR /app
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
COPY --chown=appuser:appgroup --from=builder /main ./main
USER appuser

EXPOSE 8080
CMD ["./main"]
