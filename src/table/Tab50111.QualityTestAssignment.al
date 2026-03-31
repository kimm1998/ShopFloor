table 50111 "Quality Test Assignment"
{
    DataClassification = CustomerContent;
    Caption = 'Quality Test Assignment';

    fields
    {
        field(1; "Entry Type"; Option)
        {
            DataClassification = CustomerContent;
            Caption = 'Entry Type';
            OptionMembers = "Item","Item Category","Work Center","Operation";
            OptionCaption = 'Item,Item Category,Work Center,Operation';
        }
        field(2; "No."; Code[20])
        {

        }
        field(3; "Test Code"; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Test Code';
            TableRelation = "Quality Test";
        }
        field(4; "Mandatory"; Boolean)

        {
            DataClassification = CustomerContent;
            Caption = 'Mandatory';
        }
        field(5; "Sampling Frequency %"; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Sampling Frequency %';
            MinValue = 0;
            MaxValue = 100;
            InitValue = 100;
        }
        field(7; "Item Filter"; text[2048])
        {
            TableRelation = Item;
            ValidateTableRelation = false;

        }
        field(9; "Work Center Filter"; text[2048])
        {
            ValidateTableRelation = false;
            TableRelation = "Work Center";
        }
        field(10; "Model Filter"; text[2048])
        { }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
        key(TestCode; "Test Code")
        {
        }
    }
    trigger OnInsert()
    var
        QualityTestSetup: Record "Shop Floor Setup";
        NoSeriesMgt: Codeunit "No. Series";
        myInt: Integer;
    begin
        QualityTestSetup.Get();
        if rec."No." = '' then
            rec."No." := NoSeriesMgt.GetNextNo(QualityTestSetup."Quality Assign Nos.", WorkDate());

    end;

    
}