table 50110 "Quality Test"
{
    DataClassification = CustomerContent;
    Caption = 'Quality Test';
    DrillDownPageId = "Quality Test List";
    LookupPageId = "Quality Test List";

    fields
    {
        field(1; "Test Code"; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Test Code';
        }
        field(2; Description; Text[100])
        {
            DataClassification = CustomerContent;
            Caption = 'Description';
        }
        field(3; "Test Type"; Option)
        {
            DataClassification = CustomerContent;
            Caption = 'Test Type';
            OptionMembers = "Pass/Fail","Measured";
            OptionCaption = 'Pass/Fail,Measured';
        }
        field(4; "Min Value"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Minimum Value';
            BlankZero = true;
        }
        field(5; "Max Value"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Maximum Value';
            BlankZero = true;
        }
        field(6; "Unit of Measure"; Code[10])
        {
            DataClassification = CustomerContent;
            Caption = 'Unit of Measure';
            TableRelation = "Unit of Measure";
        }
        field(7; "Acceptance Criteria"; Text[250])
        {
            DataClassification = CustomerContent;
            Caption = 'Acceptance Criteria';
        }
        field(8; "Test Instructions"; Text[2048])
        {
            DataClassification = CustomerContent;
            Caption = 'Test Instructions';
        }
        field(9; "Picture"; Media)
        {
            DataClassification = CustomerContent;
            Caption = 'Picture';
        }
        field(10; "Mandatory"; Boolean)
        {
            DataClassification = CustomerContent;
            Caption = 'Mandatory';
        }
        field(11; "Frequency %"; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Frequency %';
            MinValue = 0;
            MaxValue = 100;
            InitValue = 100;
        }
    }

    keys
    {
        key(PK; "Test Code")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    var
        ShopFloorSetup: Record "Shop Floor Setup";
        NoSeriesMgt: Codeunit "No. Series";
    begin
        ShopFloorSetup.Get();
        if "Test Code" = '' then
            NoSeriesMgt.AreRelated(ShopFloorSetup."Quality Test Nos.", xRec."Test Code");
    end;
}