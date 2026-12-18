import pytest
from fastapi.testclient import TestClient

from app.main import app, tasks

client = TestClient(app)


@pytest.fixture(autouse=True)
def clear_tasks():
    tasks.clear()
    yield
    tasks.clear()


def test_create_list_complete_and_delete_task():
    created = client.post("/tasks", json={"title": "Write tests"})
    assert created.status_code == 201
    task = created.json()
    assert task["title"] == "Write tests"
    assert task["done"] is False

    assert client.get("/tasks").json() == [task]
    completed = client.patch(f"/tasks/{task['id']}")
    assert completed.status_code == 200
    assert completed.json()["done"] is True
    assert client.delete(f"/tasks/{task['id']}").status_code == 204
    assert client.get("/tasks").json() == []


def test_rejects_empty_title_and_returns_404_for_missing_task():
    assert client.post("/tasks", json={"title": ""}).status_code == 422
    assert client.patch("/tasks/999").status_code == 404
    assert client.delete("/tasks/999").status_code == 404


def test_health_endpoints():
    assert client.get("/health/live").json() == {"status": "alive"}
    assert client.get("/health/ready").json() == {"status": "ready"}
