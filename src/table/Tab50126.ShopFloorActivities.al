table 50126 "Shop Floor Activity"
{
    DataClassification = CustomerContent;
    Caption = 'Shop Floor Activity';

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            NotBlank = true;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(3; "Production Order Required"; Boolean)
        {

        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        TestField(Code);
    end;
}