---
title: RibosomeAnalysis.jl
summary: A Julia package and command-line toolkit for reproducible analysis of ribosome structures, antibiotic binding sites, and molecular dynamics trajectories.
status: Released
category: Computational structural biology
technologies: [Julia, BioStructures.jl, MDAnalysis]
year: 2026
github: https://github.com/eganeganegan/RibosomeAnalysis.jl
docs: https://eganeganegan.github.io/RibosomeAnalysis.jl/stable/
featured: true
order: 5
---

## From a structure to a binding site

RibosomeAnalysis.jl reads PDB and mmCIF structures and lets you identify an antibiotic by its chain and residue identifiers. From there, you can map the surrounding residues, inspect atom-to-atom contacts, and export selections to PyMOL or ChimeraX. The mmCIF reader keeps both author and label identifiers so selections can be traced back to the deposited structure.

## Comparing structures and trajectories

The toolkit matches residues across structures, aligns corresponding coordinates, and measures changes in geometry and contacts. For molecular dynamics trajectories, it can track how often a contact appears and estimate uncertainty across independent replicas. The command-line workflows save run metadata alongside tables and figures so the analysis can be repeated.

Distance-based contacts describe geometry. Interpreting a contact as a hydrogen bond requires additional criteria, and estimating binding affinity requires a separate analysis.

[Read the package documentation](https://eganeganegan.github.io/RibosomeAnalysis.jl/stable/).
