# Address Book  -  build with:  make      test with:  make test
all:
	gcc contact.c file.c main.c populate.c -o a.out

# scripted keystrokes through the real program (runs in a temporary folder, contacts.txt is not touched)
test: all
	bash tests/smoke_test.sh ./a.out

clean:
	rm -f a.out

.PHONY: all test clean
