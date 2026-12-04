#!/usr/bin/env bash
# Black-box test for the Address Book: feeds scripted keystrokes to the real program and checks what it prints.
# usage: bash tests/smoke_test.sh ./a.out        (runs in a temporary folder, your contacts.txt is never touched)
EXE=$(realpath "${1:-./a.out}")
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
cd "$work" || exit 1
pass=0; fail=0

run()  { printf "$1" | timeout 5 "$EXE" | sed 's/\x1b\[[0-9;]*m//g'; }   # run one scripted session, colours removed
has()  { if grep -qF -- "$2" <<<"$1"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $3  (missing: $2)"; fi; }
hasnt(){ if grep -qF -- "$2" <<<"$1"; then fail=$((fail+1)); echo "FAIL: $3  (found: $2)"; else pass=$((pass+1)); fi; }

# 1. a first start loads the 10 sample contacts
out=$(run '6\n');                       has "$out" "Total Contacts : 10"            "first start has 10 sample contacts"
has "$out" "Goodbye"                                                                  "exit message"

# 2. sorting
out=$(run '5\n1\n6\n');                 has "$(grep -m1 '║ 1 ' <<<"$out")" "Alice Smith"   "sort by name: Alice first"
out=$(run '5\n3\n6\n');                 has "$(grep -m1 '║ 1 ' <<<"$out")" "alice@example.com" "sort by email: alice first"
out=$(run '5\n2\n6\n');                 has "$(grep -m1 '║ 1 ' <<<"$out")" "0987654321" "sort by phone: 0987654321 first"
out=$(run '5\n9\n6\n');                 has "$out" "Invalid sort choice"             "bad sort choice"
out=$(run '5\nabc\n6\n');               has "$out" "Please enter a number from 1 to 4" "sort choice not a number"

# 3. menu errors
out=$(run 'abc\n9\n6\n');               has "$out" "Invalid input!"                  "menu: letters"
has "$out" "Invalid menu choice!"                                                     "menu: 9"

# 4. add: every validation message, then a good contact
out=$(run '1\n\nAl\nAl3x Kumar\nAjay Kumar\n12345\n5555555555\n98765abcde\n9876543210\nnoatsign\na@b@c.com\nnodot@gmailcom\na@b.c.com\n@gmail.com\najay@.com\najay@gmail.\najay@gmail.org\nAJAY@gmail.com\najay@gmail.com\n6\n')
has "$out" "Name must contain at least 3 letters"          "name: too short"
has "$out" "Name must contain only alphabets and spaces"   "name: digit"
has "$out" "exactly 10 digits"                             "phone: length"
has "$out" "start with 6 to 9"                             "phone: first digit"
has "$out" "only digits"                                   "phone: letters"
has "$out" "Missing @ symbol"                              "email: no @"
has "$out" "only one @ symbol"                             "email: two @"
has "$out" "Missing dot"                                   "email: no dot"
has "$out" "only one dot"                                  "email: two dots"
has "$out" "characters before @"                           "email: nothing before @"
has "$out" "between @ and dot"                             "email: nothing between"
has "$out" "characters after dot"                          "email: nothing after dot"
has "$out" "must end with .com"                            "email: not .com"
has "$out" "only lowercase letters, digits, @ and ."       "email: capital letters"
has "$out" "Contact created successfully!"                 "add: success"

# 5. duplicates
out=$(run '1\nAjay Kumar\nBob Jones\n9876543210\n7000000001\najay@gmail.com\nbob2@company.com\n6\n')
has "$out" "This name already exists"                      "duplicate name"
has "$out" "This phone number already exists"              "duplicate phone"
has "$out" "This email already exists"                     "duplicate email"

# 6. persistence: the new contact is in the file and is loaded again
has "$(cat contacts.txt)" "Ajay Kumar,9876543210,ajay@gmail.com" "new contact is in contacts.txt"
has "$(cat contacts.txt)" "Bob Jones,7000000001,bob2@company.com" "second new contact is in contacts.txt"
out=$(run '6\n');                       has "$out" "Total Contacts : 12"             "loaded again after restart (10 samples + 2 added)"

# 7. search: prefix, any capitals, three fields
out=$(run '2\n1\nAJ\n1\n6\n');          has "$out" "Name  : Ajay Kumar"              "search name prefix, capitals ignored"
out=$(run '2\n2\n98765\n1\n6\n');       has "$out" "Name  : Ajay Kumar"              "search phone prefix"
out=$(run '2\n3\najay@\n1\n6\n');       has "$out" "Name  : Ajay Kumar"              "search email prefix"
out=$(run '2\n1\nzzz\n6\n');            has "$out" "Contact not found"               "search: no match"
out=$(run '2\n7\n6\n');                 has "$out" "Invalid search choice"           "search: bad choice"

# 8. edit contact number 2 (the file order is: John Doe, Alice Smith, Bob Johnson, Carol White, ...)
out=$(run '3\n2\nBobby Johnson\n9111122223\nbobby@company.com\n6\n'); has "$out" "Contact updated successfully!" "edit: success"
has "$(sed -n 2p contacts.txt)" "Bobby Johnson,9111122223,bobby@company.com"           "edit: saved to file"
out=$(run '3\n99\n6\n');                has "$out" "Contact number does not exist"   "edit: bad number"
out=$(run '3\nx\n6\n');                 has "$out" "Please enter a valid number"     "edit: not a number"

# 9. delete contact number 4 (Carol White): n cancels, x is rejected, y removes and the list closes the gap
out=$(run '4\n4\nn\n6\n');              has "$out" "Delete cancelled"                "delete: n"
out=$(run '4\n4\nx\n6\n');              has "$out" "Please enter only y or n"        "delete: x"
out=$(run '6\n');                       has "$out" "Total Contacts : 12"             "delete n/x: nothing removed"
out=$(run '4\n4\ny\n6\n');              has "$out" "Contact deleted successfully!"   "delete: y"
out=$(run '6\n');                       has "$out" "Total Contacts : 11"             "delete: count down by one"
hasnt "$(cat contacts.txt)" "Carol White"                                             "delete: Carol gone from file"

echo "$pass of $((pass+fail)) checks passed"
[ "$fail" -eq 0 ]
