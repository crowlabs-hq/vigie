#!/bin/sh
# Fetch the sources of the packages that must be compiled for Solo5: those with
# C code, and the ones that depend on them. The versions are the installed ones.
set -eu

mkdir -p vendors
for package in bstr ca-certs-nss cachet digestif flux gmp h1 httpcats kdf \
  mhttp mirage-crypto-rng-mkernel mirage-ptime mnet multipart_form \
  prettym tls utcp vif x509; do
  [ -d "vendors/$package" ] && continue
  version=$(opam var "$package:version")
  opam source "$package.$version" --dir "vendors/$package"
done

# Released zarith doesn't build with dune, this fork does.
if [ ! -d vendors/zarith ]; then
  git clone --quiet https://github.com/mirage/Zarith vendors/zarith
  git -C vendors/zarith checkout --quiet \
    df8969d9bb95cffca13e31a615189ab27ada0684
fi

# TODO: remove on next release (currently, 0.0.6
# still has memory leak issues), but fixed in this commit
mkernel=45e9fec436dc39721234708765f850263702dfb3
if [ "$(git -C vendors/mkernel rev-parse HEAD 2>/dev/null)" != "$mkernel" ]; then
  rm -rf vendors/mkernel
  git clone --quiet https://github.com/robur-coop/mkernel vendors/mkernel
  git -C vendors/mkernel checkout --quiet "$mkernel"
fi
