import unittest
from app.app import app


class ApplicationTests(unittest.TestCase):

    def setUp(self):
        self.client = app.test_client()

    def test_home(self):
        response = self.client.get("/")
        self.assertEqual(response.status_code, 200)

    def test_health(self):
        response = self.client.get("/health")
        self.assertEqual(response.status_code, 200)

    def test_ready(self):
        response = self.client.get("/ready")
        self.assertEqual(response.status_code, 200)

    def test_about(self):
        response = self.client.get("/about")
        self.assertEqual(response.status_code, 200)


if __name__ == "__main__":
    unittest.main()
