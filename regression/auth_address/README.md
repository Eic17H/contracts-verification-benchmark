# Auth Variable

## Specification
TODO

## Properties
- **auth**: `auth` returns `true` for the address set in `set`, false otherwise.
- **auth-variable**: `auth` returns `true` for the address stored in `a`, false otherwise.

## Ground truth

- [Ground truth](ground-truth.csv)
- [Solcmc/z3](solcmc-z3.csv)
- [Solcmc/Eldarica](solcmc-eld.csv)
- [Certora](certora.csv)

## Experiments
### SolCMC
#### Z3
|        | auth          | auth-variable |
|--------|---------------|---------------|
| **v1** | FN!           | TP!           |
 

#### ELD
|        | auth          | auth-variable |
|--------|---------------|---------------|
| **v1** | FN!           | TP!           |
 


### Certora
|        | auth          | auth-variable |
|--------|---------------|---------------|
| **v1** | TP!           | FN            |
 

