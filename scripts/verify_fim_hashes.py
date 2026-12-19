"""Compare reconstructed training bytes with the six reported Wazuh digests."""

import hashlib


CASES = (
    (
        "Original",
        b"Hello\r\n",
        7,
        {
            "md5": "b73bf7d3ba1a517644661bc4bcd85f9a",
            "sha1": "fedd18797811a4af659678ea5db618f8dc91480b",
            "sha256": "05ade08fcfb104f40b2536a14dfcd6e916d643f5cf8044b19028b607ae8f4908",
        },
    ),
    (
        "After append",
        b"Hello\r\nModified\r\n",
        17,
        {
            "md5": "c6f6f80f0d6dc17da869dddb7b9cb952",
            "sha1": "d4b08f656a690bbd79e8c563a9b813ef3d8900e0",
            "sha256": "49303dce19c1a8b1f38b22e1cfe44d29ba0a1a93b72629463d3f1a71619596c0",
        },
    ),
)


def main():
    matched = 0
    sizes_match = True
    for label, payload, expected_size, digests in CASES:
        size_matches = len(payload) == expected_size
        sizes_match = sizes_match and size_matches
        print(f"{label} ({len(payload)} bytes): {'PASS' if size_matches else 'FAIL'}")
        for algorithm, expected in digests.items():
            actual = hashlib.new(algorithm, payload, usedforsecurity=False).hexdigest()
            agrees = actual == expected
            matched += agrees
            print(f"  {algorithm.upper():6} {'PASS' if agrees else 'FAIL'} {actual}")
            if not agrees:
                print(f"         Expected {expected}")
    total = sum(len(digests) for _, _, _, digests in CASES)
    print(f"{matched}/{total} recorded digests matched")
    return 0 if sizes_match and matched == total else 1


if __name__ == "__main__":
    raise SystemExit(main())
