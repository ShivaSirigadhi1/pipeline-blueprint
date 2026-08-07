"""Tests for item CRUD endpoints."""

import pytest


@pytest.mark.asyncio
async def test_list_items_empty(client):
    """GET /api/v1/items should return empty list initially."""
    response = await client.get("/api/v1/items")
    assert response.status_code == 200
    assert response.json() == []


@pytest.mark.asyncio
async def test_create_item(client):
    """POST /api/v1/items should create a new item."""
    response = await client.post(
        "/api/v1/items",
        json={"name": "Test Item", "price": 9.99},
    )
    assert response.status_code == 201
    data = response.json()
    assert data["name"] == "Test Item"
    assert data["price"] == 9.99
    assert "id" in data
    assert "created_at" in data


@pytest.mark.asyncio
async def test_create_item_validation(client):
    """POST /api/v1/items should validate required fields."""
    response = await client.post(
        "/api/v1/items",
        json={"price": -1.0},
    )
    assert response.status_code == 422


@pytest.mark.asyncio
async def test_get_item(client):
    """GET /api/v1/items/{id} should return the item."""
    create_resp = await client.post(
        "/api/v1/items",
        json={"name": "Test Item", "price": 9.99},
    )
    item_id = create_resp.json()["id"]

    response = await client.get(f"/api/v1/items/{item_id}")
    assert response.status_code == 200
    assert response.json()["name"] == "Test Item"


@pytest.mark.asyncio
async def test_get_item_not_found(client):
    """GET /api/v1/items/{id} should return 404 for unknown items."""
    response = await client.get("/api/v1/items/nonexistent")
    assert response.status_code == 404


@pytest.mark.asyncio
async def test_update_item(client):
    """PATCH /api/v1/items/{id} should update the item."""
    create_resp = await client.post(
        "/api/v1/items",
        json={"name": "Original", "price": 10.0},
    )
    item_id = create_resp.json()["id"]

    response = await client.patch(
        f"/api/v1/items/{item_id}",
        json={"name": "Updated", "price": 15.0},
    )
    assert response.status_code == 200
    data = response.json()
    assert data["name"] == "Updated"
    assert data["price"] == 15.0


@pytest.mark.asyncio
async def test_delete_item(client):
    """DELETE /api/v1/items/{id} should delete the item."""
    create_resp = await client.post(
        "/api/v1/items",
        json={"name": "Delete Me", "price": 5.0},
    )
    item_id = create_resp.json()["id"]

    response = await client.delete(f"/api/v1/items/{item_id}")
    assert response.status_code == 204

    # Verify it's gone
    get_resp = await client.get(f"/api/v1/items/{item_id}")
    assert get_resp.status_code == 404


@pytest.mark.asyncio
async def test_delete_item_not_found(client):
    """DELETE /api/v1/items/{id} should return 404 for unknown items."""
    response = await client.delete("/api/v1/items/nonexistent")
    assert response.status_code == 404