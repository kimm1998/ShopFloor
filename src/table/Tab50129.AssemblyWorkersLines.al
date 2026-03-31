table 50129 "Assembly Workers Lines"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Employee No."; code[20])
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
        field(3; "Start Time"; DateTime)
        {
            DataClassification = CustomerContent;
            Caption = 'Start Time';
        }
        field(4; "End Time"; DateTime)
        {
            DataClassification = CustomerContent;
            Caption = 'End Time';
        }
        field(5; "Employee Name"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Shop Floor Employee".Name where("No." = field("Employee No.")));
        }
        field(6; "Work Center"; Code[20])
        {

        }
    }

    keys
    {
        key(PK; "Employee No.", "Line No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;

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