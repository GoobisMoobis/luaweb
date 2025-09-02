import sys
from bs4 import BeautifulSoup # pyright: ignore[reportMissingModuleSource]

def beautify_file(path: str):
    with open(path, "r", encoding="utf-8") as f:
        html = f.read()

    soup = BeautifulSoup(html, "html.parser")
    pretty_html = soup.prettify()

    with open(path, "w", encoding="utf-8") as f:
        f.write(pretty_html)

def main():
    if len(sys.argv) != 2:
        print("Usage: beautify.py <file>", file=sys.stderr)
        sys.exit(1)
    beautify_file(sys.argv[1])

if __name__ == "__main__":
    main()