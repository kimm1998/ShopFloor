table 50124 "Quality Test Assignment Lines"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Assignerment No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(2; "Order No."; Integer)
        {

        }
        field(3; "Test Code"; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Test Code';
            TableRelation = "Quality Test";
        }
        field(4; "Frequency %"; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Frequency %';
            MinValue = 0;
            MaxValue = 100;
            InitValue = 100;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                rec.Validate(Active, true);
                rec.Validate(Mandatory, true);
                Rec.Modify();

            end;
        }
        field(5; "Test Description"; text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Quality Test".Description where("Test Code" = field("Test Code")));
        }
        field(6; "Mandatory"; Boolean)
        { }
        field(7; "Active"; Boolean)
        {

        }
    }

    keys
    {
        key(Key1; "Assignerment No.", "Order No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
       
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

    procedure InitOrderNo(AssignmentNo: Code[20])
    begin
        "Order No." := GetNextOrderNo(AssignmentNo);
    end;

    procedure GetNextOrderNo(AssignmentNo: Code[20]): Integer
    var
        QualityTestAssignmentLine: Record "Quality Test Assignment Lines";
    begin
        QualityTestAssignmentLine.SetRange("Assignerment No.", AssignmentNo);
        if QualityTestAssignmentLine.FindLast() then
            exit(QualityTestAssignmentLine."Order No." + 10000)
        else
            exit(10000);
    end;

}