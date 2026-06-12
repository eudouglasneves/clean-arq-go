# Clean Architecture Challenge: Order Listing (REST, gRPC, and GraphQL)

This project is a clean architecture implementation in Go (Golang) that exposes a single `ListOrders` and `CreateOrder` use case through three different interfaces simultaneously:
1. **REST API** (using `go-chi`)
2. **gRPC** (using `google.golang.org/grpc`)
3. **GraphQL** (using `gqlgen`)

The system automatically manages startup race conditions (waiting for MySQL and RabbitMQ to be ready) and runs database migrations on boot.

---

## Technical Details & Ports

When the services are up, they are exposed on the following ports:

*   **REST API:** `8000` (Endpoints: `POST /order`, `GET /order`)
*   **gRPC Server:** `50051` (Reflection is enabled)
*   **GraphQL Server & Playground:** `8080` (Playground is available at `http://localhost:8080/`, queries/mutations target `http://localhost:8080/query`)
*   **RabbitMQ Management Console:** `15672` (Console) / `5672` (Broker)
*   **MySQL Database:** `3306`

---

## How to Run

To run the entire system including the database, RabbitMQ, and the application container with automated migrations, execute the following single command in the root directory:

```bash
docker compose up --build
```

---

## Testing the Application

### 1. REST API

You can use the `api.http` file included in the root directory of this repository with any HTTP client (like VS Code REST Client extension) to run the following endpoints:

#### Create an Order
*   **Method:** `POST`
*   **URL:** `http://localhost:8000/order`
*   **Body:**
    ```json
    {
      "id": "order-1",
      "price": 100.5,
      "tax": 10.5
    }
    ```

#### List all Orders
*   **Method:** `GET`
*   **URL:** `http://localhost:8000/order`

---

### 2. GraphQL

Open your browser and navigate to `http://localhost:8080/`. You will see the GraphQL Playground where you can execute the following operations:

#### Create an Order (Mutation)
```graphql
mutation createOrder {
  createOrder(input: {
    id: "order-2",
    Price: 200.0,
    Tax: 20.0
  }) {
    id
    Price
    Tax
    FinalPrice
  }
}
```

#### List all Orders (Query)
```graphql
query listOrders {
  listOrders {
    id
    Price
    Tax
    FinalPrice
  }
}
```

---

### 3. gRPC

You can test the gRPC service using a client like [Evans CLI](https://github.com/ktr0731/evans) since gRPC Reflection is enabled:

```bash
# Start Evans repl client connecting to the gRPC server port
evans -r repl -p 50051

# In Evans shell, select the service and call the endpoints:
package pb
service OrderService

# To create an order:
call CreateOrder

# To list all orders:
call ListOrders
```
