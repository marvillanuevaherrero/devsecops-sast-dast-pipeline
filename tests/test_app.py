from demo_app import create_app


def test_health():
    response = create_app().test_client().get("/health")
    assert response.status_code == 200
    assert response.json == {"status": "ok"}


def test_index():
    response = create_app().test_client().get("/")
    assert response.status_code == 200
    assert response.json["status"] == "ready"


def test_headers():
    response = create_app().test_client().get("/")
    assert response.headers["X-Content-Type-Options"] == "nosniff"
    assert response.headers["X-Frame-Options"] == "DENY"
    assert "default-src 'none'" in response.headers["Content-Security-Policy"]


def test_unknown_route_is_not_success():
    assert create_app().test_client().get("/does-not-exist").status_code == 404
