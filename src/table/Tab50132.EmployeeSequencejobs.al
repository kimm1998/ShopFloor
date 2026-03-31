table 50132 "Employee Sequence Jobs"
{
    DataClassification = CustomerContent;
    Caption = 'Employee Sequence Jobs';

    fields
    {
        field(1; "Production Order No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Production Order No.';
        }
        field(2; "Line No."; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Line No.';
        }
        field(3; "Item No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Item No.';
        }
        field(4; "Item Description"; Text[100])
        {
            DataClassification = CustomerContent;
            Caption = 'Item Description';
        }
        field(5; "Routing No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Routing No.';
        }
        field(6; "Operation No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Operation No.';
        }
        field(7; "Operation Description"; Text[100])
        {
            DataClassification = CustomerContent;
            Caption = 'Operation Description';
        }
        field(8; "Work Center No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Work Center No.';
        }
        field(9; "Work Center Name"; Text[100])
        {
            DataClassification = CustomerContent;
            Caption = 'Work Center Name';
        }
        field(10; "Quantity"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Quantity';
        }
        field(11; "Remaining Quantity"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Remaining Quantity';
        }
        field(12; "Status"; Enum "Prod. Order Routing Status")
        {
            DataClassification = CustomerContent;
            Caption = 'Status';
        }
        field(13; "Start Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Start Date';
        }
        field(14; "Due Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Due Date';
        }
        field(15; "Priority"; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Priority';
        }
        field(16; "User ID"; Code[50])
        {
            DataClassification = EndUserIdentifiableInformation;
            Caption = 'User ID';
            TableRelation = User."User Name";
            ValidateTableRelation = false;
        }
        field(17; "Time Sheet Entry No."; Integer)
        {

        }
        field(18; "Previous Operation No."; Code[30])
        { }
        field(19; "Setup Time"; Decimal)
        {

        }
        field(20; "Production Order Quantity"; Decimal)
        {
            Caption = 'Production Order Quantity';
            FieldClass = FlowField;
            CalcFormula = lookup("Prod. Order Line".Quantity where("Line No." = field("Line No."), "Prod. Order No." = field("Production Order No."), Status = const(Released)));
        }
        field(21; "Received Quantity"; Decimal)
        {
            Caption = 'Received Quantity';
            FieldClass = FlowField;
            CalcFormula = sum("Capacity Ledger Entry"."Output Quantity" where("Order No." = field("Production Order No."), "Order Type" = filter(Production), "Operation No." = field("Previous Operation No."), "Item No." = field("Item No.")));

        }
        field(22; "Finished Quantity"; Decimal)
        {
            Caption = 'Finished Quantity';
            FieldClass = FlowField;
            CalcFormula = sum("Capacity Ledger Entry"."Output Quantity" where("Order No." = field("Production Order No."), "Order Type" = filter(Production), "Operation No." = field("Operation No."), "Item No." = field("Item No.")));
        }
        field(23; "Setup UOM"; Code[20])
        {

        }
        field(24; "Routing Link Code"; Code[10])
        { }
        field(25; "Starting Date-Time"; DateTime) { Caption = 'Starting Date-Time'; }
        field(26; "Ending Date-Time"; DateTime) { Caption = 'Ending Date-Time'; }
        field(27; "Non-conformity total"; Decimal)
        {
            Caption = 'Non-conformity';
            FieldClass = FlowField;
            CalcFormula = sum("Shop Time Sheet"."Rejected Quantity" where("Production Order No." = field("Production Order No."), "Operation No." = field("Operation No."), "Routing No." = field("Routing No."), "Line No." = field("Line No.")));
        }
        field(28; "Employee No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Employee No.';

        }
        field(29; "sequence"; Integer)
        {
            DataClassification = CustomerContent;
        }
    }
    keys
    {
        key(PK; "Employee No.", "sequence", "Production Order No.", "Line No.", Status, "Operation No.", "Routing No.")
        {
            Clustered = true;
        }
        key(Priority; Priority)
        {
        }
        key(DueDate; "Due Date")
        {
        }
    }
    procedure GetNextSequence(): Integer
    var
        EmployeeSequenceJobsRec: Record "Employee Sequence Jobs";
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        empNo: Code[20];

    begin
        if ShopFloorEmployee.GetByUser(UserId()) then;
        if ShopFloorEmployee."Active Employee user" <> '' then
            empNo := ShopFloorEmployee."Active Employee user"
        else
            empNo := ShopFloorEmployee."No.";
        EmployeeSequenceJobsRec.SetRange("Employee No.", empNo);
        EmployeeSequenceJobsRec.SetAscending("sequence", true);
        if EmployeeSequenceJobsRec.FindLast() then
            exit(EmployeeSequenceJobsRec.sequence + 1)
        else
            exit(1);
    end;
}