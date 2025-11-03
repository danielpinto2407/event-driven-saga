CREATE TABLE saga_state (
    saga_id VARCHAR(36) PRIMARY KEY,
    order_id VARCHAR(36) NOT NULL,
    current_step VARCHAR(100) NOT NULL,
    status VARCHAR(50) NOT NULL,
    compensation_required BOOLEAN DEFAULT FALSE,
    data JSONB,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_saga_state_order FOREIGN KEY (order_id) REFERENCES orders(id)
);

CREATE INDEX idx_saga_state_order_id ON saga_state(order_id);
CREATE INDEX idx_saga_state_status ON saga_state(status);