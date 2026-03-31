table 50103 "Shop Floor Employee Group"
{
    DataClassification = CustomerContent;
    Caption = 'Shop Floor Employee Group';
    DrillDownPageId = "Shop Floor Employee Groups";
    LookupPageId = "Shop Floor Employee Groups";

    fields
    {
        field(1; "Code"; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Code';
        }
        field(2; Description; Text[100])
        {
            DataClassification = CustomerContent;
            Caption = 'Description';
        }
        field(3; "Supervisor No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Supervisor No.';
            TableRelation = "Shop Floor Employee"."No." where("Role Type" = const("Team Leader"));
        }
        field(5; "Dispatch Filter"; Text[2048])
        {
            Caption = 'Dispatch Filter';
        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }
}