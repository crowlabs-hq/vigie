vigie.hvt: vendors
	dune build --profile=release ./_build/solo5/bin/main.exe
	strip -o $@ _build/solo5/bin/main.exe

vendors:
	./source.sh

format:
	dune fmt

# only to typecheck what builds without Solo5 (on my macOS)
macos-typecheck:
	dune build @_build/default/lib/check

clean:
	dune clean
	rm -f vigie.hvt

.PHONY: vigie.hvt vendors clean
