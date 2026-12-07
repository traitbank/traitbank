SHELL = /bin/bash

all: dist/trait.tsv dist/term.tsv dist/taxon.tsv dist/source.tsv dist/README.md

clean:
	rm -rf data/ dist/ tmp/

dist/README.md:
	mkdir -p dist
	touch dist/README.md

dist/HEAD: dist/README.md
	preston track --algo md5 "https://zenodo.org/api/communities/traitbank"
	# retrieve files associated with traitbank deposits
	preston verify --algo md5 --remote https://zenodo.org
	preston head --algo md5 > dist/HEAD
	cp -r data dist/
	# record provenance in README.md
	echo -e "## Provenance\n\nOrigin of this traitbank dataset is available via version " >> dist/README.md
	cat dist/HEAD >> dist/README.md
	echo -e "\n and their associated provenance log\n\`\`\`" >> dist/README.md
	preston ls --algo md5 >> dist/README.md
	echo -e "\n\`\`\`" >> dist/README.md

dist/trait.json: dist/HEAD
	mkdir -p dist
	cat dist/HEAD | preston cat \
	  | grep hasVersion \
	  | grep traits.tsv \
	  | grep -E "^<https://zenodo.org/(api/){0,1}records/.*" \
	  | sed -E 's|^(<https://zenodo.org/(api/){0,1}records/)([0-9]+)(.*)(hash://md5/[a-f0-9]{32}).*|{ "tb:resourceUrl": "https://doi.org/10.5281/zenodo.\3", "tb:resourceID": "\5" }|g' \
	  | sort | uniq \
	  > dist/trait-files.json
	  cat dist/trait-files.json \
	  | jq --raw-output '.["tb:resourceID"]' \
	  | xargs -I{} bash -c "preston cat {} | mlr --itsvlite --ojsonl --no-auto-unflatten cat | jq -c '. += {\"tb:resourceID\" : \"{}\" }'" \
	  > dist/trait.json.tmp
	  cat dist/trait.json.tmp \
	  | mlr --ijsonl --ojsonl join -j 'tb:resourceID' -f dist/trait-files.json \
	  > dist/trait.json
	  rm dist/trait.json.tmp

dist/trait.tsv: dist/trait.json json2tsv.jq
	cat header.json | jq --raw-output '. | @tsv' > dist/trait.tsv
	cat dist/trait.json | jq --raw-output -f json2tsv.jq >> dist/trait.tsv

dist/term.tsv: dist/HEAD
	cat dist/HEAD | preston cat | grep hasVersion | grep terms | preston cat > dist/term.tsv

dist/taxon.tsv: dist/HEAD
	cat dist/HEAD | preston cat | grep hasVersion | grep tbHierarchy | preston cat > dist/taxon.tsv

dist/source.tsv: dist/HEAD
	cat dist/HEAD | preston cat | grep hasVersion | grep sources | preston cat > dist/source.tsv

