# SOI estate tax data

Programs that read IRS Statistics of Income (SOI) estate tax tables and combine them into one benchmark file, `merged_estate_tax_data.dta`, for the SCF tax models.

**Status: draft, not yet run in Stata.** Four repositories share one data folder: `soi-income-tax-data`, `soi-estate-tax-data`, `scf-data`, and `tax-models`. They pass results to each other only through files in that folder.

| Folder | Contents |
|---|---|
| `programs/` | Programs |
| `config/` | Path file and an example of the personal data folder setting |
| `docs/` | Data list, known issues, and notes |

This repository reads and writes `Data/soi.estate.tax.data` in the data folder.

## Set up

1. Clone this repository to a folder with no spaces in its path, such as `C:/TPC/soi-estate-tax-data`.
2. Copy `config/paths_local.example.do` to `C:/TPC/paths_local.do`, next to the repositories. One file covers all of them.
3. In that file, set `dataroot` to the shared drive or to a test copy.

## Run

```stata
cd "C:/TPC/soi-estate-tax-data/programs"
do "merge_soi_estate_tax_data.do"
```

Outputs replace the files already in the data folder, so other programs will read the new ones. Test on a copy first, and save to the shared drive only from the `main` branch.

## Make a change

Create a branch, edit and test, commit, then open a pull request. Edit the file itself, not a copy with a date or initials in its name.

No data or results belong in this repository. See [docs/data_files.md](docs/data_files.md) for the data and [docs/known_issues.md](docs/known_issues.md) for open problems.
