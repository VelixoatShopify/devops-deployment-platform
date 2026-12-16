import pytest

from app.config import build_app_info


def test_build_app_info_returns_correct_details():
    result = build_app_info("deployment-app", "development")

    assert result == {
        "app_name": "deployment-app",
        "environment": "development"
    }


def test_build_app_info_rejects_empty_app_name():
    with pytest.raises(ValueError, match="app_name"):
        build_app_info("", "development")


def test_build_app_info_rejects_empty_environment():
    with pytest.raises(ValueError, match="environment"):
        build_app_info("deployment-app", "")
