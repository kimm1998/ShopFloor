table 50102 "ShopFloor Employee Ledgers"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = ToBeClassified;
            AutoIncrement = true;
        }

        field(2; "Employee No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }

        field(3; "Employee Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }

        field(4; "Start Date Time"; DateTime)
        {
            DataClassification = ToBeClassified;
        }

        field(5; "End Date Time"; DateTime)
        {
            DataClassification = ToBeClassified;
        }

        field(6; "Timesheet Entry No."; Integer)
        {
            DataClassification = ToBeClassified;
        }

        field(7; "Serial No."; Code[50])
        {
            DataClassification = ToBeClassified;
        }

        field(8; "Production No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }

        field(9; "Item No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
    }

    trigger OnInsert()
    begin
    end;

    trigger OnModify()
    begin
    end;

    trigger OnDelete()
    begin
    end;

    trigger OnRename()
    begin
    end;
}
