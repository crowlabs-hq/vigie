vigie.hvt: vendors
	dune build --profile=release ./_build/solo5/bin/main.exe
	strip -o $@ _build/solo5/bin/main.exe

vendors:
	./source.sh

clean:
	dune clean
	rm -f vigie.hvt

.PHONY: vigie.hvt clean
