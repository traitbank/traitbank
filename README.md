[![TraitBank Snapshot](../../actions/workflows/make.yml/badge.svg)](../../actions/workflows/make.yml)

# TraitBank Index

:warning: work in progress

These are the resources that make up traitbank, as found via 

```bash
preston track --no-cache "https://zenodo.org/api/communities/traitbank/records" \
 | grep -Eo "https://zenodo.org/api/records/[0-9]+/files/[^>]+" \
 | sort \
 | uniq
```

```
https://zenodo.org/api/records/23427002/files/taxon.txt/content
https://zenodo.org/api/records/23427002/files/traits.tsv/content
https://zenodo.org/api/records/23427093/files/taxon.txt/content
https://zenodo.org/api/records/23427093/files/traits.tsv/content
https://zenodo.org/api/records/23427230/files/taxon.txt/content
https://zenodo.org/api/records/23427230/files/traits.tsv/content
https://zenodo.org/api/records/23503206/files/taxon.txt/content
https://zenodo.org/api/records/23503206/files/traits.tsv/content
https://zenodo.org/api/records/23505417/files/taxon.tsv/content
https://zenodo.org/api/records/23505417/files/traits.tsv/content
https://zenodo.org/api/records/23737342/files/taxon.txt/content
https://zenodo.org/api/records/23737342/files/traits.tsv/content
https://zenodo.org/api/records/23751776/files/taxon.tsv/content
https://zenodo.org/api/records/23751776/files/traits.tsv/content
https://zenodo.org/api/records/23900379/files/taxon.tsv/content
https://zenodo.org/api/records/23900379/files/traits.tsv/content
https://zenodo.org/api/records/23923832/files/taxon.tsv/content
https://zenodo.org/api/records/23923832/files/traits.tsv/content
https://zenodo.org/api/records/24091267/files/taxon.tsv/content
https://zenodo.org/api/records/24091267/files/traits.tsv/content
https://zenodo.org/api/records/24168648/files/terms_1.0.tsv/content
https://zenodo.org/api/records/24502812/files/tbHierarchyV092.tsv/content
https://zenodo.org/api/records/24511015/files/taxon.tsv/content
https://zenodo.org/api/records/24511015/files/traits.tsv/content
https://zenodo.org/api/records/24511996/files/taxon.tsv/content
https://zenodo.org/api/records/24511996/files/traits.tsv/content
https://zenodo.org/api/records/24702955/files/sources.tsv/content
https://zenodo.org/api/records/24756642/files/occurrences.txt/content
https://zenodo.org/api/records/24756642/files/taxon.tsv/content
https://zenodo.org/api/records/24756642/files/traits.tsv/content
https://zenodo.org/api/records/24756901/files/taxon.txt/content
https://zenodo.org/api/records/24756901/files/traits.tsv/content
https://zenodo.org/api/records/24757470/files/taxon.tsv/content
https://zenodo.org/api/records/24757470/files/traits.tsv/content
https://zenodo.org/api/records/24758759/files/taxon.tsv/content
https://zenodo.org/api/records/24758759/files/traits.tsv/content
https://zenodo.org/api/records/24758891/files/taxon.tsv/content
https://zenodo.org/api/records/24758891/files/traits.tsv/content
https://zenodo.org/api/records/24789049/files/taxon.tsv/content
https://zenodo.org/api/records/24789049/files/traits.tsv/content
https://zenodo.org/api/records/24789126/files/taxon.txt/content
https://zenodo.org/api/records/24789126/files/traits.tsv/content
https://zenodo.org/api/records/24789233/files/taxon.txt/content
https://zenodo.org/api/records/24789233/files/traits.tsv/content
https://zenodo.org/api/records/24791624/files/occurrences.txt/content
https://zenodo.org/api/records/24791624/files/taxon.tsv/content
https://zenodo.org/api/records/24791624/files/traits.tsv/content
https://zenodo.org/api/records/24791763/files/taxon.txt/content
https://zenodo.org/api/records/24791763/files/traits.tsv/content
```

## Building TraitBank

To compile traitbank from their sources, please run the following on a ```*nix``` system with GNU Make, Bash, jq, mlr and preston available:

```
make
```

after getting this repository copied (e.g., using ```git clone```, or download a zip archive) onto a ```*nix``` system that has GNU Make and Bash available.

This should generate a ```dist``` folder with files like ```dist/traits.tsv``` in it. The recipe for creating TraitBank is stored in [```Makefile```](./Makefile)
