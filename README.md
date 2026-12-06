<div align="center">

<img src="assets/banner.svg" alt="Address Book in C - a menu-driven contact manager" width="100%"/>

### A menu-driven **contact manager** in pure C that **validates every entry** and **saves to a file**.

![language](https://img.shields.io/badge/language-C-1f9bd1?style=for-the-badge&logo=c&logoColor=white)
![menu](https://img.shields.io/badge/menu-add%20%C2%B7%20search%20%C2%B7%20edit%20%C2%B7%20delete%20%C2%B7%20sort-7e57d6?style=for-the-badge)
![rules](https://img.shields.io/badge/validation%20rules-19-e2508d?style=for-the-badge)
![tests](https://img.shields.io/badge/scripted%20checks-45%20passed-13a58c?style=for-the-badge)
![license](https://img.shields.io/badge/license-MIT-97ca00?style=for-the-badge)
![storage](https://img.shields.io/badge/storage-contacts.txt-e8a317?style=for-the-badge)

[**Live demo**](#-live-demo) · [**Features**](#-features) · [**Validation**](#-validation) · [**How it works**](#-how-it-works) · [**Sorting**](#-sorting) · [**Storage**](#-storage) · [**Build and run**](#-build-and-run) · [**Next steps**](#-next-steps)

</div>

<p align="center"><img src="assets/divider.svg" alt="" width="100%"/></p>

<sub>Every picture on this page is an animated SVG that loops by itself (no video, no JavaScript). View this page on github.com in a normal browser to see them move.</sub>

<p align="center"><img src="assets/features.svg" alt="Address Book features: add contacts, search, edit and delete, sort, 19 validation rules, saved to a file" width="100%"/></p>


<p align="center"><img src="assets/h-demo.svg" alt="01 Live demo" width="100%"/></p>

<a id="-live-demo"></a>

Real keystrokes, real output. This terminal shows what the program printed when I ran it, not answers typed by hand.

<p align="center"><img src="assets/terminal.svg" alt="Animated terminal: sort and list, add a contact, rejected bad input, search, edit and delete, saved to contacts.txt" width="100%"/></p>

A first start (no `contacts.txt` yet) loads **10 sample contacts**, so you can try every menu item at once:

```console
$ ./a.out
  Enter your choice: 5
  Enter sort choice: 1
  Sorting contacts by name...

║ 1     ║ Alice Smith          ║ 0987654321   ║ alice@example.com            ║
║ 2     ║ Bob Johnson          ║ 1112223333   ║ bob@company.com              ║
║ 3     ║ Carol White          ║ 4445556666   ║ carol@company.com            ║
║ 4     ║ David Brown          ║ 7778889999   ║ david@example.com            ║
║ 5     ║ Eve Davis            ║ 6665554444   ║ eve@example.com              ║
```

<p align="center"><img src="assets/divider.svg" alt="" width="100%"/></p>


<p align="center"><img src="assets/h-features.svg" alt="02 Features" width="100%"/></p>

<a id="-features"></a>

| Menu | Action | What it does |
|:---:|---|---|
| **1** | Add contact | Asks for name, phone and email. Each one is checked before it is accepted. The contact is saved to `contacts.txt` at once. |
| **2** | Search | By name, phone or email. Matches the **start** of the text and ignores capital letters, so `al` finds `Alice Smith`. |
| **3** | Edit | Pick a contact by its number and enter a new name, phone and email. The new values go through the same checks. |
| **4** | Delete | Pick a contact by its number. It asks `y` or `n` first. After a delete the list closes the gap. |
| **5** | List and sort | Shows all contacts as a table, sorted by name, phone or email. |
| **6** | Exit | Leaves the program. Nothing is lost, because every change was already saved. |

<p align="center"><img src="assets/divider.svg" alt="" width="100%"/></p>


<p align="center"><img src="assets/h-validation.svg" alt="03 Validation" width="100%"/></p>

<a id="-validation"></a>

Bad data never reaches the list. Each field is checked rule by rule, the **first broken rule is named**, and the program asks again.

<p align="center"><img src="assets/validation.svg" alt="Animated checklist: the name Al is rejected at the third rule, the phone 5555555555 at the second, the email ajay@gmail.org at the third, then good values are accepted" width="100%"/></p>

| Field | Rules (19 in total) |
|---|---|
| **Name** (4) | not empty · only letters and spaces · at least 3 letters · not used before |
| **Phone** (4) | exactly 10 characters · starts with 6, 7, 8 or 9 · digits only · not used before |
| **Email** (11) | not empty · only lowercase letters, digits, `@` and `.` · has an `@` · only one `@` · has a dot · only one dot · text before the `@` · text between `@` and the dot · text after the dot · ends with `.com` · not used before |

The menus are checked too. Letters where a number is expected print `Invalid input!`, and a number outside the menu prints `Invalid menu choice!`.

<p align="center"><img src="assets/divider.svg" alt="" width="100%"/></p>


<p align="center"><img src="assets/h-how.svg" alt="04 How it works" width="100%"/></p>

<a id="-how-it-works"></a>

<p align="center"><img src="assets/pipeline.svg" alt="Animated flow: load, fill, menu, act, check, save" width="100%"/></p>

### Project structure

```text
address-book-in-c/
├── main.c            menu loop, the switch on your choice
├── contact.c         create, search, edit, delete, list and sort, plus all validation
├── contact.h         Contact and AddressBook structs, MAX_CONTACTS, prototypes
├── file.c / file.h   saveContactsToFile() and loadContactsFromFile()
├── populate.c / .h   10 sample contacts for a first start
├── contacts.txt      the saved data, one contact per line
├── tests/            scripted test (45 checks)
└── assets/           the animated pictures on this page
```

| Function | File | Job |
|---|---|---|
| `initialize()` | contact.c | loads `contacts.txt`; fills the list with samples if the file is empty |
| `createContact()` | contact.c | asks for the three fields, validates them, saves |
| `searchContact()` | contact.c | prefix search on name, phone or email |
| `editContact()` | contact.c | replaces a contact after validating the new values |
| `deleteContact()` | contact.c | asks `y` or `n`, shifts the list left, saves |
| `listContacts()` | contact.c | bubble sort on the chosen key, then prints the table |
| `saveContactsToFile()` | file.c | writes `name,phone,email` lines |
| `loadContactsFromFile()` | file.c | reads them back with `fscanf` |

<p align="center"><img src="assets/divider.svg" alt="" width="100%"/></p>


<p align="center"><img src="assets/h-sort.svg" alt="05 Sorting" width="100%"/></p>

<a id="-sorting"></a>

`listContacts()` uses **bubble sort**. Two neighbours are compared with `strcmp()`, and they swap places when they are in the wrong order. The sort key is your choice: **1** name, **2** phone, **3** email.

<p align="center"><img src="assets/sort.svg" alt="Animated bubble sort of six contacts by name, 15 comparisons, ending sorted" width="100%"/></p>

> **Good to know:** sorting reorders the list in memory, so the **next save writes the contacts to the file in that order**. I checked it: sort by name, then add a contact, and `contacts.txt` is in alphabetical order with the new person at the end.

<p align="center"><img src="assets/divider.svg" alt="" width="100%"/></p>


<p align="center"><img src="assets/h-storage.svg" alt="06 Storage" width="100%"/></p>

<a id="-storage"></a>

Contacts live in a plain text file, **one line per contact**: `name,phone,email`. At start the program reads each line into a `Contact`, and the whole list is one `AddressBook` struct.

<p align="center"><img src="assets/storage.svg" alt="Animated: one line of contacts.txt split at the commas into name[50], phone[20] and email[50], filling a 120-byte Contact inside the 100-slot AddressBook" width="100%"/></p>

```c
#define MAX_CONTACTS 100

typedef struct
{
    char name[50];
    char phone[20];
    char email[50];
} Contact;                         /* 120 bytes (measured with sizeof) */

typedef struct
{
    Contact contacts[MAX_CONTACTS];
    int contactCount;
} AddressBook;                     /* 12,004 bytes (measured with sizeof) */
```

<p align="center"><img src="assets/stats.svg" alt="Address Book by the numbers: 1,108 lines of C, 19 validation rules, 100 contacts, 120 bytes per contact, 0 Valgrind errors" width="100%"/></p>

<p align="center"><img src="assets/divider.svg" alt="" width="100%"/></p>


<p align="center"><img src="assets/h-build.svg" alt="07 Build and run" width="100%"/></p>

<a id="-build-and-run"></a>

```bash
git clone https://github.com/uppalapati-Ajay/Address-Book-in-C.git
cd Address-Book-in-C

make            # builds ./a.out  (same as: gcc contact.c file.c main.c populate.c -o a.out)
./a.out         # run it

make test       # 45 scripted checks, run in a temporary folder (your contacts.txt is never touched)
```

The test feeds keystrokes to the real program and checks what it prints: the first-start list, all three sort keys, every validation message, duplicates, search, edit, delete, and that a new contact is still there after a restart.

**Memory check:** one session using add, search, sort, edit and delete ran under `valgrind --leak-check=full` with **0 errors**. The program uses plain arrays and never calls `malloc`, so there is nothing to leak.

<p align="center"><img src="assets/divider.svg" alt="" width="100%"/></p>


<p align="center"><img src="assets/h-next.svg" alt="08 Next steps" width="100%"/></p>

<a id="-next-steps"></a>

<p align="center"><img src="assets/roadmap.svg" alt="Roadmap: done items and the next ideas" width="100%"/></p>

I like to be honest about what is not finished yet:

- **Input length is not limited.** The `scanf` calls read a whole line, and the buffers are 50 and 20 characters. Width limits such as `%49[^\n]` would make it safe against very long input.
- **End of input can loop.** If the input stream ends in the middle of a prompt (for example Ctrl+D), the validation loop keeps asking. Checking the return value of `scanf` fixes it.
- **At most 100 contacts.** `MAX_CONTACTS` is a fixed array. A list that grows with `malloc` / `realloc` would remove the limit.
- **Compiler notes.** Building with `-Wall -Wextra` prints 8 warnings, all about ignoring the return value of `scanf`. That is the same fix as above.

Ideas and pull requests are welcome.

## License

MIT, see [LICENSE](LICENSE).

<p align="center"><img src="assets/footer.svg" alt="Made by Ajay Chowdary Uppalapati, github.com/uppalapati-Ajay" width="100%"/></p>
