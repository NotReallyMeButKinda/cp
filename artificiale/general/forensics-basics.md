# Forensics questions: the basics

Forensics questions are text files on the desktop ("Forensics Question 1.txt"). Each is worth
a lot of points and **can be destroyed by your own hardening**, so answer them first.
OS-specific commands are in `forensics.md` in each OS folder.

## How to answer

- Open the file, read the question, put the answer on the `ANSWER:` line exactly in the
  format given (case, spaces, slashes matter). Save the file.
- Don't edit anything else in the file.
- Check the scoring report — a correct answer shows up immediately.

## Recognizing encodings

| Looks like | Probably |
|---|---|
| Letters, digits, `+` `/`, ends in `=` or `==` | Base64 |
| Only `0-9` and `a-f` | Hex |
| Only 0s and 1s in groups of 8 | Binary (8 bits = 1 character) |
| Normal-looking letters that don't make words | ROT13 / Caesar shift |
| `%20`, `%3A`, … | URL encoding |
| 32 hex chars / 40 / 64 | MD5 / SHA1 / SHA256 hash (can't be "decoded") |

## Tips

- Copy the evidence somewhere safe (or write it down) before you delete malware or a user —
  a later question may need it.
- If a question asks about something you already deleted, check the trash / Recycle Bin.
- Answer format examples in the question are exact: if it says `C:\Users\bob\file.txt`,
  don't write `c:/users/bob/file.txt`.
