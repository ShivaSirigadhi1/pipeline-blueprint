"""Tests for health check endpoints."""

import pytest


@pytest.mark.asyncio
async def test_liveness(client):
    """GET /healthz should return 200."""
    response = await client.get("/healthz")
    assert response.status_code == 200
    assert response.text == "ok"


@pytest.mark.asyncio
async def test_readiness(client):
    """GET /readyz should return 200."""
    response = await client.get("/readyz")
    assert response.status_code == 200
    assert response.text == "ok"


@pytest.mark.asyncio
async def test_root(client):
    """GET / should return service info."""
    response = await client.get("/")
    assert response.status_code == 200
    data = response.json()
    assert "service" in data
    assert "version" in data
    assert "environment" in data


@pytest.mark.asyncio
async def test_version(client):
    """GET /api/v1/version should return version info."""
    response = await client.get("/api/v1/version")
    assert response.status_code == 200
    data = response.json()
    assert "version" in data
    assert "commit" in data
    assert "build_time" in data