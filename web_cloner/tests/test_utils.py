import unittest
from pathlib import Path
from core.utils import safe_filename, validate_url

class TestUtils(unittest.TestCase):
    
    def test_safe_filename(self):
        self.assertEqual(safe_filename("https://example.com"), "index.html")
        self.assertEqual(safe_filename("https://example.com/page"), "page.html")
        self.assertEqual(safe_filename("https://example.com/page.html"), "page.html")
    
    def test_validate_url(self):
        self.assertTrue(validate_url("https://example.com"))
        self.assertTrue(validate_url("http://example.com"))
        self.assertFalse(validate_url("not-a-url"))
        self.assertFalse(validate_url(""))

if __name__ == '__main__':
    unittest.main()
