table 50131 "ONT Shopfloor Dispatch Buf"
{
    Caption = 'Shopfloor Dispatch Buffer';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Prod. Order No."; Code[20]) { Caption = 'Prod. Order No.'; }
        field(2; "Prod. Order Line No."; Integer) { Caption = 'Line No.'; }
        field(3; "Item No."; Code[20]) { Caption = 'Item No.'; }
        field(4; "Item Description"; Text[100]) { Caption = 'Item Description'; }
        field(5; "Routing Ref. No."; Integer) { Caption = 'Routing Ref. No.'; }
        field(6; "Operation No."; Code[20]) { Caption = 'Operation No.'; }
        field(7; "Operation Description"; Text[100]) { Caption = 'Operation Description'; }
        field(8; "Work Center No."; Code[20]) { Caption = 'Work Center No.'; }
        field(9; "Machine Center No."; Code[20]) { Caption = 'Machine Center No.'; }
        field(10; "Quantity (Base)"; Decimal) { Caption = 'Quantity (Base)'; }
        field(11; "Remaining Qty. (Base)"; Decimal) { Caption = 'Remaining Qty. (Base)'; }
        field(12; Status; Enum "Production Order Status") { Caption = 'Status'; }
        field(13; "Due Date"; Date) { Caption = 'Due Date'; }
        field(14; "Starting Date-Time"; DateTime) { Caption = 'Starting Date-Time'; }
        field(15; "Ending Date-Time"; DateTime) { Caption = 'Ending Date-Time'; }
        field(16; "Work/Machine Caption"; Text[30]) { Caption = 'Work/Machine'; }
        field(17; "Production Order Quantity"; Decimal)
        {
            Caption = 'Production Order Quantity';
            FieldClass = FlowField;
            CalcFormula = lookup("Prod. Order Line".Quantity where("Routing Reference No." = field("Routing Ref. No."), "Prod. Order No." = field("Prod. Order No."), Status = const(Released)));
        }
        field(18; "Received Quantity"; Decimal)
        {
            Caption = 'Received Quantity';
            FieldClass = FlowField;
            CalcFormula = sum("Capacity Ledger Entry"."Output Quantity" where("Order No." = field("Prod. Order No."), "Order Type" = filter(Production), "Operation No." = field("Previous Operation No.")));

        }
        field(19; "Finished Quantity"; Decimal)
        {
            Caption = 'Finished Quantity';
            FieldClass = FlowField;
            CalcFormula = sum("Capacity Ledger Entry"."Output Quantity" where("Order No." = field("Prod. Order No."), "Order Type" = filter(Production), "Operation No." = field("Operation No.")));
        }
        field(20; "Previous Operation No."; Code[30])
        { }
    }

    keys
    {
        key(PK; "Prod. Order No.", "Prod. Order Line No.", "Operation No.")
        {
            Clustered = true;
        }
        key(ByWork; "Work Center No.", "Machine Center No.") { }
    }
}
