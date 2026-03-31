table 50122 "Shop Time Sheet Line"
{
    DataClassification = CustomerContent;
    Caption = 'Shop Time Sheet Line';

    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Entry No.';
            TableRelation = "Shop Time Sheet";
        }
        field(2; "Line No."; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Line No.';
        }
        field(3; "Time Type"; Option)
        {
            DataClassification = CustomerContent;
            Caption = 'Time Type';
            OptionMembers = Setup,Run,Break,Other;
            OptionCaption = 'Setup,Run,Break,Other';
        }
        field(4; "Start Time"; DateTime)
        {
            DataClassification = CustomerContent;
            Caption = 'Start Time';
        }
        field(5; "End Time"; DateTime)
        {
            DataClassification = CustomerContent;
            Caption = 'End Time';
        }
        field(6; min; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'minutes';
            DecimalPlaces = 0 : 5;
            MinValue = 0;
        }
        field(7; Description; Text[100])
        {
            DataClassification = CustomerContent;
            Caption = 'Description';
        }
    }

    keys
    {
        key(PK; "Entry No.", "Line No.")
        {
            Clustered = true;
        }
    }
}