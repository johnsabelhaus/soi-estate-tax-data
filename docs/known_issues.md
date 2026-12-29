# Known issues

Found in the December 2026 copy of the shared drive. Apart from file locations, the programs were left as they were.

1. **One program relies on another.** `percent_take_spousal_deduction_figs.do` does not call the path file. Run `merge_soi_estate_tax_data.do` first in the same session.
