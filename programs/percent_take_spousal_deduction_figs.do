/******************************************************************************
This program plots the proportion of SOI estate that take the spousal deduction.

This is a test
******************************************************************************/

use $soiesttaxdatapath/merged_estate_tax_data, clear

keep year category size_class gross_estate_n gross_estate_a bequest_surviving_spouse_n bequest_surviving_spouse_a

* Generate variables for percentage of filers who took the surviving sposue deduction and the percentage of gross estate amount
gen bequest_surviving_spouse_n_per = bequest_surviving_spouse_n / gross_estate_n
gen bequest_surviving_spouse_a_per = bequest_surviving_spouse_a / gross_estate_a

* Keep only totals
keep if size_class == 100

    // Scale variables
    foreach v in gross_estate_a bequest_surviving_spouse_a {
        replace `v' = `v' / 1000000
		*dividing by a million but the amount comes in thousands, so this is in billions
    }
    
    foreach v in gross_estate_n bequest_surviving_spouse_n {
        replace `v' = `v' / 1000
    }

  
    // Common graph options
    local graph_opts graphregion(ifcolor(white) fcolor(white) lcolor(white) icolor(white))
    local graph_opts `graph_opts' legend(order(1 "Nontaxable" 2 "Taxable") row(4) region(lcolor(white)))
    local graph_opts `graph_opts' title("") xtitle("Tax Year") xlab(1995(1)2022, angle(45))
    
    // Surviving spouse deduction count graph
    gr tw ///
        (scatter bequest_surviving_spouse_n year if category=="nontaxable", ms(O) mcolor(orange)) ///
        (scatter bequest_surviving_spouse_n year if category=="taxable", ms(Oh) mcolor(green)), ///
        `graph_opts' ytitle("Number of Takers of Surviving Spouse Deduction (thousands)")
    qui gr export $output_figures_path/surviving_spouse_deduction_takers_count.png, replace
    
    // Surviving spouse deduction amount graph
    gr tw ///
        (scatter bequest_surviving_spouse_a year if category=="nontaxable", ms(O) mcolor(orange)) ///
        (scatter bequest_surviving_spouse_a year if category=="taxable", ms(Oh) mcolor(green)), ///
        `graph_opts' ytitle("Dollar Amount Taken in Surviving Spouse Deduction (billions)")
    qui gr export $output_figures_path/surviving_spouse_deduction_takers_amount.png, replace

	
    // Common graph options
    local graph_opts graphregion(ifcolor(white) fcolor(white) lcolor(white) icolor(white))
    local graph_opts `graph_opts' legend(order(1 "All" 2 "Nontaxable" 3 "Taxable") row(4) region(lcolor(white)))
    local graph_opts `graph_opts' title("") xtitle("Tax Year") xlab(1995(1)2022, angle(45))	
	
	
    // Proportion of people who took the surviving spouse deduction count graph
    gr tw ///
		(scatter bequest_surviving_spouse_n_per year if category=="all", ms(Oh) mcolor(blue)) ///
        (scatter bequest_surviving_spouse_n_per year if category=="nontaxable", ms(Oh) mcolor(orange)) ///
        (scatter bequest_surviving_spouse_n_per year if category=="taxable", ms(Oh) mcolor(green)), ///
        `graph_opts' ytitle("Proportion Who Take Surv Spouse Deduction")
    qui gr export $output_figures_path/surviving_spouse_deduction_takers_perc.png, replace
    
    // Proportion of gross estate taken in surviving spouse deduction graph
    gr tw ///
		(scatter bequest_surviving_spouse_a_per year if category=="all", ms(Oh) mcolor(blue)) ///
        (scatter bequest_surviving_spouse_a_per year if category=="nontaxable", ms(Oh) mcolor(orange)) ///
        (scatter bequest_surviving_spouse_a_per year if category=="taxable", ms(Oh) mcolor(green)), ///
        `graph_opts' ytitle("Proportion Total Gross Estates Taken Via Surv Spouse Deduction")
    qui gr export $output_figures_path/surviving_spouse_deduction_taken_amount_perc.png, replace
	
	