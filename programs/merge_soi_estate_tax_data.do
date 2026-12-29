/******************************************************************************
This program imports SOI filing-year estate tax data tables and turns them 
into a dataset for use with the SCF wealth transfer taxes model 
******************************************************************************/

/*******************************************************************************
Set filepaths and tax parameters
*******************************************************************************/
do "../config/paths.do"

/*******************************************************************************
Set locals and parameters for importing that vary by year - 1995-2000
*******************************************************************************/

local cellrange_95_1 "A9:AA29"
local columns_95_1 "B C D E F G H I K L M N O P Q R T U V W X Y Z AA"
local variables_95_1 "gross_estate personal_residence oth_real_estate re_partnerships farm_assets limited_partnerships oth_noncorp mortgages_notes taxable_estate adj_taxable_gifts adj_taxable_estate tent_estate_tax"
local drop_95_1 "J S"

local cellrange_95_2 "A35:AA55"
local columns_95_2 "B C D E F G H I K L M N O P Q R T U V W X Y Z AA"
local variables_95_2 "closely_held_stock oth_stock state_local_bonds fed_savings_bonds annuities depletable_intangible art oth_assets gift_tax total_tax_pre_credits allowable_unified_credit state_death_tax_credit"
local drop_95_2 "J S"

local cellrange_95_3 "A65:AA85"
local columns_95_3 "B C D E F G H I K L M N O P Q R T U V W X Y Z AA"
local variables_95_3 "oth_fed_bonds corp_foreign_bonds bond_funds unclassifiable_mut_funds funeral_expenses executors_commissions attorneys_fees oth_expenses_losses oth_tax_credits net_estate_tax gen_skipping_tax community_property"
local drop_95_3 "J S"

local cellrange_95_4 "A91:AA111"
local columns_95_4 "B C D E F G H I K L M N O P Q R T U V W X Y Z AA"
local variables_95_4 "cash cash_mgmt_accounts insurance_face_value insurance_policy_loans debt_mortgages bequest_surviving_spouse charitable_ded total_allowable_ded total_mut_fund total_joint_property total_lifetime_transfers qual_term_interest_trusts"
local drop_95_4 "J S"

foreach i in 0 96 97 98 99 {
	forvalues j = 1/4 {
		local cellrange_`i'_`j' "`cellrange_95_`j''"
		local columns_`i'_`j' "`columns_95_`j''"
		local variables_`i'_`j' "`variables_95_`j''"
		local drop_`i'_`j' "`drop_95_`j''"
}
}

local cellrange_95_4 "A91:AA111"
local columns_95_4 "B C D E F G H I K L M N O P Q R V W X Y Z AA"
local variables_95_4 "cash cash_mgmt_accounts insurance_face_value insurance_policy_loans debt_mortgages bequest_surviving_spouse charitable_ded total_allowable_ded total_joint_property total_lifetime_transfers qual_term_interest_trusts"
local drop_95_4 "J S T U" 

foreach i in 0 95 96 97 98 99 {
	if `i'==95 {
		local append "es1age"
	}
	else if `i'==96 {
		local append "es1bge"
	}
	else if `i'==97 {
		local append "es1cge"
	}
	else if `i'==98 {
		local append "es01a"
	}
	else if `i'==99 {
		local append "es01b"
	}
	else if `i'==0 {
		local append "0es01c"
	}
	
*loop over rows in the sheet 
forvalues r=1/4 {

*import excel 
clear all
import excel using "$input_datapath/`i'`append'.xlsx", sheet("Sheet1") cellrange(`cellrange_`i'_`r'')

*set vector to use for renaming
local variable_vector ""

foreach v of local variables_`i'_`r' {
	*SOI has variables for both number and amount
	foreach l in n a {
		local variable_vector "`variable_vector' `v'_`l'"
	}
}

*rename variables
ren A size_class
ren (`columns_`i'_`r'') (`variable_vector')

*drop unnecessary vars
drop `drop_`i'_`r''

*destring asterisk and missing vars
foreach v of local variable_vector {
	capture confirm string var `v'
	if _rc==0 {
		replace `v'="0" if `v'=="--"
		destring `v', replace ignore("* ,")
	}
} 

*generate category (all, taxable, nontaxable)
gen category="nontaxable"
replace category="taxable" if _n<15
replace category="all" if _n<8
order category size_class

*reformat size classes
replace size_class=strtrim(size_class)
replace size_class="1" if size_class=="$600,000 under $1,000,000" | size_class=="Under $1.0 million"
replace size_class="2" if size_class=="Under $1.5 million"
replace size_class="3" if size_class=="Under $2.0 million"
replace size_class="4" if size_class=="Under $3.5 million"
replace size_class="5" if size_class=="Under $5.0 million" | size_class=="Under $5 million"
replace size_class="6" if size_class=="Under $10.0 million" | size_class=="Under $10 million"
replace size_class="7" if size_class=="$1.0 million < $1.5 million"
replace size_class="8" if size_class=="$1.5 million < $2.0 million"
replace size_class="9" if size_class=="$1,000,000 under $2,500,000" | size_class=="$1.0 million < $2.5 million"
replace size_class="10" if size_class=="$2.0 million < $3.5 million"
replace size_class="11" if size_class=="$2,500,000 under $5,000,000" | size_class=="$2.5 million < $5.0 million"
replace size_class="12" if size_class=="$3.5 million < $5.0 million"
replace size_class="13" if size_class=="$5,000,000 under $10,000,000" | size_class=="$5.0 million < $10.0 million" | size_class=="$5 million < $10 million"
replace size_class="14" if size_class=="$10,000,000 under $20,000,000" | size_class=="$10.0 million < $20.0 million" | size_class=="$10 million < $20 million"
replace size_class="15" if size_class=="$20,000,000 or more" | size_class=="$20.0 million or more" | size_class=="$20 million or more"
replace size_class="16" if size_class=="$20 million < $50 million"
replace size_class="17" if size_class=="$50 million or more"
replace size_class="100" if inlist(size_class, "All returns, total", "All Returns", "All returns", "Taxable returns, total", "All Taxable Returns", "All taxable returns", "Nontaxable returns, total", "All Nontaxable Returns", "All nontaxable returns")
destring size_class, replace

save "$intermediate_datapath/row_`r'_`i'", replace

}

*merge rows back together
use "$intermediate_datapath/row_1_`i'" ,clear
forvalues r=2/4 {
	merge 1:1 category size_class using "$intermediate_datapath/row_`r'_`i'"
	drop _merge
}

save "$intermediate_datapath/data_`i'", replace
forvalues r=1/4 {
	erase "$intermediate_datapath/row_`r'_`i'.dta"
}

}

/*******************************************************************************
Set locals and parameters for importing that vary by year - 2001-2022
*******************************************************************************/

/*
Notes: 
-annuities in 1995-2000 changed to retirement_assets in 2001
-oth_stock in 1995-2000 changed to pub_traded_stock in 2001
-qual_term_interest_trusts in 1995-2000 changed to qual_term_interest_prop in 2001
-state_death_tax_credit for decedents pre 2005, state_death_tax_ded for decedents 2005+
-cash + cash_mgmt_accounts pre 2007, cash_assets 2007+ (includes bank accounts, CDs, etc.)
-limited_partnerships pre 2007 split into private_equity_hedge_funds + oth_limited_partnerships 2007+
-fed_savings_bonds + oth_fed_bonds pre 2013, 2013+ fed_bonds
-insurance_face_value and insurance_policy_loans pre 2013, 2013+ net_life_insurance
*/

*2001
local cellrange_1 "A11:CT39"
local columns_1 "C D E F G H I J K L M N O P Q R S T U V W X Y Z AA AB AC AD AE AF AG AH AI AJ AK AL AM AN AO AP AQ AR AS AT AU AV AW AX AY AZ BA BB BC BD BE BF BG BH BI BJ BK BL BM BN BO BP BQ BR BS BT BU BV BW BX BY BZ CA CB CC CD CE CF CG CH CI CJ CK CL CM CN CO CP CQ CR CS CT"
local drop_1 "B"
local variables_1 "gross_estate personal_residence oth_real_estate re_partnerships closely_held_stock pub_traded_stock state_local_bonds fed_savings_bonds oth_fed_bonds corp_foreign_bonds bond_funds unclassifiable_mut_funds cash cash_mgmt_accounts insurance_face_value insurance_policy_loans farm_assets limited_partnerships oth_noncorp mortgages_notes retirement_assets depletable_intangible art oth_assets funeral_expenses executors_commissions attorneys_fees oth_expenses_losses debt_mortgages bequest_surviving_spouse charitable_ded total_allowable_ded taxable_estate adj_taxable_gifts adj_taxable_estate tent_estate_tax gift_tax total_tax_pre_credits allowable_unified_credit state_death_tax_credit oth_tax_credits net_estate_tax gen_skipping_tax community_property total_mut_fund total_joint_property total_lifetime_transfers qual_term_interest_prop"
local taxable_1 10
local nontaxable_1 19

*2002-2004
forvalues i=2/4 {
	foreach parameter in cellrange columns drop variables {
		local `parameter'_`i' "``parameter'_1'"
	}
	foreach parameter in taxable nontaxable {
		local `parameter'_`i' ``parameter'_1'
	}
}

*2005
local cellrange_5 "A11:CV36"
local columns_5 "C D E F G H I J K L M N O P Q R S T U V W X Y Z AA AB AC AD AE AF AG AH AI AJ AK AL AM AN AO AP AQ AR AS AT AU AV AW AX AY AZ BA BB BC BD BE BF BG BH BI BJ BK BL BM BN BO BP BQ BR BS BT BU BV BW BX BY BZ CA CB CC CD CE CF CG CH CI CJ CK CL CM CN CO CP CQ CR CS CT CU CV"
local drop_5 "B"
local variables_5 "gross_estate personal_residence oth_real_estate re_partnerships closely_held_stock pub_traded_stock state_local_bonds fed_savings_bonds oth_fed_bonds corp_foreign_bonds bond_funds unclassifiable_mut_funds cash cash_mgmt_accounts insurance_face_value insurance_policy_loans farm_assets limited_partnerships oth_noncorp mortgages_notes retirement_assets depletable_intangible art oth_assets funeral_expenses executors_commissions attorneys_fees oth_expenses_losses debt_mortgages bequest_surviving_spouse charitable_ded total_allowable_ded state_death_tax_ded taxable_estate adj_taxable_gifts adj_taxable_estate tent_estate_tax gift_tax total_tax_pre_credits allowable_unified_credit state_death_tax_credit oth_tax_credits net_estate_tax gen_skipping_tax community_property total_mut_fund total_joint_property total_lifetime_transfers qual_term_interest_prop"
local taxable_5 9
local nontaxable_5 17

*2006
foreach parameter in cellrange columns drop variables {
	local `parameter'_6 "``parameter'_5'"
}
foreach parameter in taxable nontaxable {
	local `parameter'_6 ``parameter'_5'
}

*2007
local cellrange_7 "A13:CQ35"
local columns_7 "B C D E F G H I J K L M N O P Q R S T U V W X Y Z AA AB AC AD AE AF AG AH AI AJ AK AL AM AN AO AP AQ AR AS AT AU AV AW AX AY AZ BA BB BC BD BE BF BG BH BI BJ BK BL BM BN BO BP BQ BR BS BT BU BV BW BX BY BZ CA CB CC CD CE CF CG CH CI CJ CK CL CM CN CO CP CQ"
local drop_7 ""
local variables_7 "gross_estate personal_residence oth_real_estate re_partnerships closely_held_stock pub_traded_stock state_local_bonds fed_savings_bonds oth_fed_bonds corp_foreign_bonds bond_funds unclassifiable_mut_funds cash_assets insurance_face_value insurance_policy_loans farm_assets private_equity_hedge_funds oth_limited_partnerships oth_noncorp mortgages_notes retirement_assets depletable_intangible art oth_assets funeral_expenses executors_commissions attorneys_fees oth_expenses_losses debt_mortgages bequest_surviving_spouse charitable_ded total_allowable_ded state_death_tax_ded taxable_estate adj_taxable_gifts adj_taxable_estate tent_estate_tax gift_tax total_tax_pre_credits allowable_unified_credit oth_tax_credits net_estate_tax community_property total_mut_fund total_joint_property total_lifetime_transfers qual_term_interest_prop"
local taxable_7 8 
local nontaxable_7 15

*2008-2009
forvalues i=8/9 {
	foreach parameter in cellrange columns drop variables {
		local `parameter'_`i' "``parameter'_7'"
	}
	foreach parameter in taxable nontaxable {
		local `parameter'_`i' ``parameter'_7'
	}
}

*2010
local cellrange_10 "A13:CO32"
local columns_10 "B C D E F G H I J K L M N O P Q R S T U V W X Y Z AA AB AC AD AE AF AG AH AI AJ AK AL AM AN AO AP AQ AR AS AT AU AV AW AX AY AZ BA BB BC BD BE BF BG BH BI BJ BK BL BM BN BO BP BQ BR BS BT BU BV BW BX BY BZ CA CB CC CD CE CF CG CH CI CJ CK CL CM CN CO"
local drop_10 ""
local variables_10 "gross_estate personal_residence oth_real_estate re_partnerships closely_held_stock pub_traded_stock state_local_bonds fed_savings_bonds oth_fed_bonds corp_foreign_bonds bond_funds unclassifiable_mut_funds cash_assets insurance_face_value insurance_policy_loans farm_assets private_equity_hedge_funds oth_limited_partnerships oth_noncorp mortgages_notes retirement_assets depletable_intangible art oth_assets funeral_expenses executors_commissions attorneys_fees oth_expenses_losses debt_mortgages bequest_surviving_spouse charitable_ded total_allowable_ded state_death_tax_ded taxable_estate adj_taxable_gifts adj_taxable_estate tent_estate_tax gift_tax total_tax_pre_credits allowable_unified_credit net_estate_tax community_property total_mut_fund total_joint_property total_lifetime_transfers qual_term_interest_prop"
local taxable_10 7 
local nontaxable_10 13

*2011
foreach parameter in columns drop variables {
	local `parameter'_11 "``parameter'_10'"
}
foreach parameter in taxable nontaxable {
	local `parameter'_11 ``parameter'_10'
}
local cellrange_11 "A11:CO30"

*2012
local cellrange_12 "A9:CK25"
local columns_12 "B C D E F G H I J K L M N O P Q R S T U V W X Y Z AA AB AC AD AE AF AG AH AI AJ AK AL AM AN AO AP AQ AR AS AT AU AV AW AX AY AZ BA BB BC BD BE BF BG BH BI BJ BK BL BM BN BO BP BQ BR BS BT BU BV BW BX BY BZ CA CB CC CD CE CF CG CH CI CJ CK"
local drop_12 ""
local variables_12 "gross_estate personal_residence oth_real_estate re_partnerships closely_held_stock pub_traded_stock state_local_bonds fed_savings_bonds oth_fed_bonds corp_foreign_bonds bond_funds unclassifiable_mut_funds cash_assets insurance_face_value insurance_policy_loans farm_assets private_equity_hedge_funds oth_limited_partnerships oth_noncorp mortgages_notes retirement_assets depletable_intangible art oth_assets funeral_expenses executors_commissions attorneys_fees oth_expenses_losses debt_mortgages bequest_surviving_spouse charitable_ded total_allowable_ded state_death_tax_ded taxable_estate adj_taxable_gifts adj_taxable_estate tent_estate_tax gift_tax total_tax_pre_credits allowable_unified_credit net_estate_tax community_property total_joint_property total_lifetime_transfers"
local taxable_12 6 
local nontaxable_12 11

*2013
local cellrange_13 "A9:CK26"
local columns_13 "B C D E F G H I J K L M N O P Q R S T U V W X Y Z AA AB AC AD AE AF AG AH AI AJ AK AL AM AN AO AP AQ AR AS AT AU AV AW AX AY AZ BA BB BC BD BE BF BG BH BI BJ BK BL BM BN BO BP BQ BR BS BT BU BV BW BX BY BZ CA CB CC CD CE CF CG CH CI CJ CK"
local drop_13 ""
local variables_13 "gross_estate personal_residence oth_real_estate re_partnerships closely_held_stock pub_traded_stock state_local_bonds fed_bonds corp_foreign_bonds bond_funds unclassifiable_mut_funds unallocated_investments cash_assets net_life_insurance farm_assets private_equity_hedge_funds oth_limited_partnerships oth_noncorp mortgages_notes retirement_assets depletable_intangible art oth_assets funeral_expenses executors_commissions attorneys_fees oth_expenses_losses debt_mortgages bequest_surviving_spouse charitable_ded total_allowable_ded state_death_tax_ded taxable_estate adj_taxable_gifts adj_taxable_estate tent_estate_tax gift_tax total_tax_pre_credits deceased_spouse_unused_excl allowable_unified_credit net_estate_tax community_property total_joint_property total_lifetime_transfers"
local taxable_13 7 
local nontaxable_13 13

*2014-2016
forvalues i=14/16 {
	foreach parameter in cellrange columns drop variables {
		local `parameter'_`i' "``parameter'_13'"
	}
	foreach parameter in taxable nontaxable {
		local `parameter'_`i' ``parameter'_13'
	}
}

*2017
local cellrange_17 "A9:CK26"
local columns_17 "B C D E F G H I J K L M N O P Q R S T U V W X Y Z AA AB AC AD AE AF AG AH AI AJ AK AL AM AN AO AP AQ AR AS AT AU AV AW AX AY AZ BA BB BC BD BE BF BG BH BI BJ BK BL BM BN BO BP BQ BR BS BT BU BV BW BX BY BZ CA CB CC CD CE CF CG CH CI CJ CK"
local drop_17 ""
local variables_17 "gross_estate personal_residence oth_real_estate re_partnerships closely_held_stock pub_traded_stock state_local_bonds fed_bonds corp_foreign_bonds bond_funds unclassifiable_mut_funds unallocated_investments cash_assets net_life_insurance farm_assets private_equity_hedge_funds oth_limited_partnerships oth_noncorp mortgages_notes retirement_assets depletable_intangible art oth_assets total_allowable_ded funeral_expenses executors_commissions attorneys_fees oth_expenses_losses debt_mortgages bequest_surviving_spouse charitable_ded state_death_tax_ded taxable_estate adj_taxable_gifts adj_taxable_estate tent_estate_tax gift_tax total_tax_pre_credits deceased_spouse_unused_excl allowable_unified_credit net_estate_tax community_property total_joint_property total_lifetime_transfers"
local taxable_17 7 
local nontaxable_17 13

*2018
foreach parameter in cellrange columns drop variables {
	local `parameter'_18 "``parameter'_17'"
}
foreach parameter in taxable nontaxable {
	local `parameter'_18 ``parameter'_17'
}

*2019
local cellrange_19 "A9:CK23"
local columns_19 "B C D E F G H I J K L M N O P Q R S T U V W X Y Z AA AB AC AD AE AF AG AH AI AJ AK AL AM AN AO AP AQ AR AS AT AU AV AW AX AY AZ BA BB BC BD BE BF BG BH BI BJ BK BL BM BN BO BP BQ BR BS BT BU BV BW BX BY BZ CA CB CC CD CE CF CG CH CI CJ CK"
local drop_19 ""
local variables_19 "gross_estate personal_residence oth_real_estate re_partnerships closely_held_stock pub_traded_stock state_local_bonds fed_bonds corp_foreign_bonds bond_funds unclassifiable_mut_funds unallocated_investments cash_assets net_life_insurance farm_assets private_equity_hedge_funds oth_limited_partnerships oth_noncorp mortgages_notes retirement_assets depletable_intangible art oth_assets community_property total_joint_property total_lifetime_transfers total_allowable_ded funeral_expenses executors_commissions attorneys_fees oth_expenses_losses debt_mortgages bequest_surviving_spouse charitable_ded state_death_tax_ded taxable_estate adj_taxable_gifts adj_taxable_estate tent_estate_tax gift_tax total_tax_pre_credits deceased_spouse_unused_excl allowable_unified_credit net_estate_tax"
local taxable_19 6 
local nontaxable_19 11

*2020
foreach parameter in cellrange columns drop variables {
	local `parameter'_20 "``parameter'_19'"
}
foreach parameter in taxable nontaxable {
	local `parameter'_20 ``parameter'_19'
}

*2021
local cellrange_21 "A9:CM23"
local columns_21 "B C D E F G H I J K L M N O P Q R S T U V W X Y Z AA AB AC AD AE AF AG AH AI AJ AK AL AM AN AO AP AQ AR AS AT AU AV AW AX AY AZ BA BB BC BD BE BF BG BH BI BJ BK BL BM BN BO BP BQ BR BS BT BU BV BW BX BY BZ CA CB CC CD CE CF CG CH CI CJ CK CL CM"
local drop_21 ""
local variables_21 "gross_estate net_worth personal_residence oth_real_estate re_partnerships closely_held_stock pub_traded_stock state_local_bonds fed_bonds corp_foreign_bonds bond_funds unclassifiable_mut_funds unallocated_investments cash_assets net_life_insurance farm_assets private_equity_hedge_funds oth_limited_partnerships oth_noncorp mortgages_notes retirement_assets depletable_intangible art oth_assets community_property total_joint_property total_lifetime_transfers total_allowable_ded funeral_expenses executors_commissions attorneys_fees oth_expenses_losses debt_mortgages bequest_surviving_spouse charitable_ded state_death_tax_ded taxable_estate adj_taxable_gifts adj_taxable_estate tent_estate_tax gift_tax total_tax_pre_credits deceased_spouse_unused_excl allowable_unified_credit net_estate_tax"
local taxable_21 6 
local nontaxable_21 11

*2022
foreach parameter in cellrange columns drop variables {
	local `parameter'_22 "``parameter'_21'"
}
foreach parameter in taxable nontaxable {
	local `parameter'_22 ``parameter'_21'
}

/*******************************************************************************
Loop over years and import the excel files
*******************************************************************************/

forvalues i = 1/22 {
	
*determine sheet name
if `i' < 6 {
	local book "0`i'es01fyx"
	local sheet "0`i'es01fyr.xls"
}
else if `i' >= 6 & `i' < 10 {
	local book "0`i'es01fy"
	local sheet "0`i'es01fy.xls"
}
else if `i' >= 10 & `i' <18 {
	local book "`i'es01fy"
	local sheet "`i'es01fy.xls"
}
else if `i' == 18 {
	local book "`i'es01fy"
	local sheet "Table 1"
}
else if `i' > 18 {
	local book "`i'es01fy"
	local sheet "`i'es01fy.xls"
}


*import excel 
clear all
import excel using "$input_datapath/`book'.xlsx", sheet("`sheet'") cellrange(`cellrange_`i'')

*set vector to use for renaming
local variable_vector ""

foreach v of local variables_`i' {
	*SOI has variables for both number and amount
	foreach l in n a {
		local variable_vector "`variable_vector' `v'_`l'"
	}
}

*drop unnecessary vars
if "`drop_`i''"!="" {
	drop `drop_`i''
}
drop if mi(C)

*rename variables
ren A size_class
ren (`columns_`i'') (`variable_vector')

*destring asterisk and missing vars
foreach v of local variable_vector {
	capture confirm string var `v'
	if _rc==0 {
		replace `v'="0" if `v'=="--"
		destring `v', replace ignore("* , d")
	}
} 

*generate category (all, taxable, nontaxable)
gen category="nontaxable"
replace category="taxable" if _n<`nontaxable_`i''
replace category="all" if _n<`taxable_`i''
order category size_class

*reformat size classes
replace size_class=strtrim(size_class)
replace size_class="1" if size_class=="$600,000 under $1,000,000" | size_class=="Under $1.0 million"
replace size_class="2" if size_class=="Under $1.5 million"
replace size_class="3" if size_class=="Under $2.0 million"
replace size_class="4" if size_class=="Under $3.5 million"
replace size_class="5" if size_class=="Under $5.0 million" | size_class=="Under $5 million"
replace size_class="6" if size_class=="Under $10.0 million" | size_class=="Under $10 million" | size_class=="Under $10 million [2]"
replace size_class="7" if size_class=="$1.0 million < $1.5 million"
replace size_class="8" if size_class=="$1.5 million < $2.0 million"
replace size_class="9" if size_class=="$1,000,000 under $2,500,000" | size_class=="$1.0 million < $2.5 million"
replace size_class="10" if size_class=="$2.0 million < $3.5 million"
replace size_class="11" if size_class=="$2,500,000 under $5,000,000" | size_class=="$2.5 million < $5.0 million"
replace size_class="12" if size_class=="$3.5 million < $5.0 million"
replace size_class="13" if size_class=="$5,000,000 under $10,000,000" | size_class=="$5.0 million < $10.0 million" | size_class=="$5 million < $10 million"
replace size_class="14" if size_class=="$10,000,000 under $20,000,000" | size_class=="$10.0 million < $20.0 million" | size_class=="$10 million < $20 million"
replace size_class="15" if size_class=="$20,000,000 or more" | size_class=="$20.0 million or more" | size_class=="$20 million or more"
replace size_class="16" if size_class=="$20 million < $50 million"
replace size_class="17" if size_class=="$50 million or more"
replace size_class="100" if inlist(size_class, "All returns, total", "All Returns", "All returns", "Taxable returns, total", "All Taxable Returns", "All taxable returns", "Nontaxable returns, total", "All Nontaxable Returns", "All nontaxable returns")
destring size_class, replace

save "$intermediate_datapath/data_`i'", replace


}	

*merge it all together
use "$intermediate_datapath/data_22", clear
gen year=2022
forvalues i=95/99 {
	append using "$intermediate_datapath/data_`i'"
	replace year=1900+`i' if mi(year)
}
forvalues i=0/21 {
	append using "$intermediate_datapath/data_`i'"
	replace year=2000+`i' if mi(year)
}
order year category size_class
sort year category size_class

*export top-line totals to a codebook file
preserve
keep if category=="all" & size_class==100
drop category size_class
export excel using "$output_tables_path/estate_tax_data_codebook.xlsx", sheet("stata", modify) firstrow(variables)
restore 

save "$output_datapath/merged_estate_tax_data", replace
exit
*gut-check variables by looking at time-series graphs
foreach v in gross_estate personal_residence oth_real_estate re_partnerships closely_held_stock corp_foreign_bonds farm_assets oth_noncorp mortgages_notes art total_joint_property attorneys_fees taxable_estate gift_tax net_estate_tax gen_skipping_tax {
gr tw ///
(scatter `v'_a year if category=="all" & size_class==100, c(l))
}