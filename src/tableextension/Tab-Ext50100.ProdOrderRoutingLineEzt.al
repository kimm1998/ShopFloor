tableextension 50100 ProdOrderRoutingLineEzt extends "Prod. Order Routing Line"
{
    fields
    {
        field(50100; "Time Sheet Entry No."; Integer)
        {

        }
        field(50102; "ShopFloor Setup Time"; Decimal)
        { }
        field(50103; "ONT Output Quantity"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("Capacity Ledger Entry"."Output Quantity" where("Order Type" = const(Production), "Order No." = field("Prod. Order No."), "Order Line No." = field("Routing Reference No."), "Operation No." = field("Operation No."), Type = field(Type), "No." = field("No.")));
            Editable = false;
        }
    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;
}