tableextension 50109 "ONT Production Order ext" extends "Production Order"
{
    fields
    {
        // field(80589; "ONT Remaining Output"; Decimal)
        // {
        //     Caption = 'Remaining Output';
        //     Editable = false;
        //     FieldClass = FlowField;
        //     DecimalPlaces = 0 : 5;
        //     CalcFormula = sum("Prod. Order Line"."Remaining Quantity" where("Prod. Order No." = field("No."), Status = field(Status)));
        // }
        // field(80590; "ONT Remaining Consumption"; Decimal)
        // {
        //     Caption = 'Remaining Consumption';
        //     Editable = false;
        //     FieldClass = FlowField;
        //     DecimalPlaces = 0 : 5;
        //     CalcFormula = sum("Prod. Order Component"."Remaining Quantity" where("Prod. Order No." = field("No."), Status = field(Status)));
        // }
        field(80591; "ONT Pending Time Cards"; Integer)
        {
            Caption = 'Pending Time Cards';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = count("Shop Time Sheet" where("Production Order No." = field("No."), Status = filter('<>Closed')));
        }

    }
}
