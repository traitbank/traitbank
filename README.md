[![TraitBank Snapshot](../../actions/workflows/make.yml/badge.svg)](../../actions/workflows/make.yml)

# TraitBank Index

:warning: work in progress

Compiles an up-to-date TraitBank corpus from the resources published in TraitBank's Zenodo community at https://zenodo.org/communities/traitbank .

## Building TraitBank

To compile traitbank from their sources available their [Zenodo](https://zenodo.org/communities/traitbank), please run the following on a ```*nix``` system with GNU Make, Bash, jq, mlr and preston available:

```
make
```

after getting this repository copied (e.g., using ```git clone```, or download a zip archive) onto a ```*nix``` system that has GNU Make and Bash available.

This should generate a ```dist``` folder with files like ```dist/traits.tsv``` in it. The recipe for creating TraitBank is stored in [```Makefile```](./Makefile)

## Resource files 

Traitbank is compiled from resource files. The following resource files are available:

 name | description
 --- | --- 
 trait.tsv.gz | contains coded traits associated with taxa as described in sources
 term.tsv.gz | contains terms (codes) used to identify specific traits
 occurrence.tsv.gz | 
 taxon.tsv.gz | taxonomic information associated with taxonomic organisms. 
 source.tsv.gz | bibliographic information of trait data sources

Note that all resource files are gzipped to optimize upload speed and lower transfer bandwidth needs. 

## Rules

 1. Only include trait records with positive integer values as taxonKey (e.g., records with taxonKey 'unmapped' are ignored). See design note by Jen Hammock at [https://github.com/traitbank/traitbank/issues/14#issuecomment-8264540654](https://github.com/traitbank/traitbank/issues/14#issuecomment-8264540654).
