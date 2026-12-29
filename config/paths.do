/*******************************************************************************
********************************************************************************
Path file for the soi-estate-tax-data repository. Every program calls it with:
  do "../config/paths.do"

Programs come from this repository. Input and output files are in the data folder
($dataroot), laid out as in T:/Users/TPC/Shared. Each person sets the data folder
in paths_local.do, either next to the repositories (one file for all of them) or
in this config folder (for this repository only). See paths_local.example.do.

Run each program with the Stata working directory set to the folder it is in.
Do not use locations with spaces, because many programs use paths without quotes.
********************************************************************************
*******************************************************************************/
capture confirm file "../config/paths.do"
if _rc {
	di as error "Wrong working directory: `c(pwd)'"
	di as error "cd into the folder that holds the program, then run it again."
	exit 601
}

*the repository is one level above the programs folder
local here = subinstr(c(pwd), "\", "/", .)
global coderoot = substr("`here'", 1, strrpos("`here'", "/") - 1)

*read the data folder setting; there is no default, so a test cannot write to T: by accident
global dataroot ""
local localfile "$coderoot/config/paths_local.do"
capture confirm file "`localfile'"
if _rc {
	local localfile "$coderoot/../paths_local.do"
	capture confirm file "`localfile'"
	if _rc {
		di as error "paths_local.do not found. See config/paths_local.example.do."
		exit 601
	}
}
do "`localfile'"
if "$dataroot"=="" {
	di as error "`localfile' did not set the dataroot global."
	exit 198
}
di as text "Data folder: $dataroot"

*folders for the calling program
global current_directory $dataroot/Data/soi.estate.tax.data
global input_datapath $current_directory/input.data
global intermediate_datapath $current_directory/intermediate.data
global output_datapath $current_directory/output.data
global output_tables_path $current_directory/output.tables
global output_figures_path $current_directory/output.figures

*SCF public data
global scfpath $dataroot/Data/scf.public.data

/*******************************************************************************
********************************************************************************
Set paths to /Data/***/output.data folders:
********************************************************************************
*******************************************************************************/
global dbdatapath $dataroot/Data/scf.db.wealth/output.data
global mortalitydatapath $dataroot/Data/mortality/output.data
global forbesdatapath $dataroot/Data/forbes/output.data
global finacctdatapath $dataroot/Data/scf.financial.accounts/output.data
global scfgovtransdatapath $dataroot/Data/scf.government.transfers/output.data
global scfhealthinsdatapath $dataroot/Data/scf.health.insurance/output.data
global scfimprentdatapath $dataroot/Data/scf.imputed.rent.ooh/output.data
global scfnipadatapath $dataroot/Data/scf.nipa/output.data
global scfpencondatapath $dataroot/Data/scf.pension.contributions/output.data
global scfstatetaxdatapath $dataroot/Data/scf.state.taxes/output.data
global soipufdatapath $dataroot/Data/soi.puf/output.data
global scfinctaxunitsdatapath $dataroot/Data/scf.income.tax.units/output.data
global soiesttaxdatapath $dataroot/Data/soi.estate.tax.data/output.data
global soiinctaxdatapath $dataroot/Data/soi.income.tax.data/output.data
global scfwealthtransfersdatapath $dataroot/Data/scf.household.wealth.transfers/output.data
global scftrusts $dataroot/Data/scf.trusts/output.data

/*******************************************************************************
********************************************************************************
Set paths to /Projects/***/output.tables folders:
********************************************************************************
*******************************************************************************/
global soiesttaxtablespath $dataroot/Projects/scf.estate.tax.baseline/output.tables
global scfincbaselinedatapath $dataroot/Projects/scf.income.tax.baseline/output.data


/*******************************************************************************
********************************************************************************
Set paths to /Models/***/output.data baseline folders:
********************************************************************************
*******************************************************************************/
global scfesttaxbaseline $dataroot/Models/estate.tax.baseline/output.data
global scfgainstaxbaseline $dataroot/Models/gains.at.death.tax.baseline/output.data
global scfinctaxbaseline $dataroot/Models/income.tax.baseline/output.data
global scfinhertaxbaseline $dataroot/Models/inheritance.tax.baseline/output.data
global scfintegratedtaxbaseline $dataroot/Models/integrated.income.tax.baseline/output.data
