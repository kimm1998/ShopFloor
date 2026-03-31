table 50125 "Quality Test Result"
{
    DataClassification = CustomerContent;
    Caption = 'Quality Test Result';

    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(2; "Production Order No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Production Order No.';
            TableRelation = "Production Order"."No." where(Status = const(Released));
        }
        field(3; "Operation No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Operation No.';
        }
        field(4; "Test Code"; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Test Code';
            TableRelation = "Quality Test";
        }
        field(5; "Test Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Test Date';
        }
        field(6; "Test Time"; Time)
        {
            DataClassification = CustomerContent;
            Caption = 'Test Time';
        }
        field(7; "Tested By"; Code[50])
        {
            DataClassification = EndUserIdentifiableInformation;
            Caption = 'Tested By';
            TableRelation = User."User Name";
            ValidateTableRelation = false;
        }
        field(8; "Result Type"; Option)
        {
            Caption = 'Result Type';
            OptionMembers = "Pass/Fail","Measured";
            OptionCaption = 'Pass/Fail,Measured';
            FieldClass = FlowField;
            CalcFormula = lookup("Quality Test"."Test Type" where("Test Code" = field("Test Code")));
            Editable = false;
        }
        field(9; "Pass/Fail Result"; Option)
        {
            DataClassification = CustomerContent;
            Caption = ' ,Pass/Fail Result';
            OptionMembers = " ",Pass,Fail;
            OptionCaption = ' ,Pass,Fail';
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                validateResultvalues;
            end;
        }
        field(10; "Graded Result"; Option)
        {
            DataClassification = CustomerContent;
            Caption = 'Graded Result';
            OptionMembers = Accepted,Rejected,"Minor Issue";
            OptionCaption = 'Accepted,Rejected,Minor Issue';
        }
        field(11; "Measured Value"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Measured Value';
        }
        field(12; "Within Tolerance"; Boolean)
        {
            DataClassification = CustomerContent;
            Caption = 'Within Tolerance';
            Editable = false;
        }
        field(13; "Comments"; Text[250])
        {
            DataClassification = CustomerContent;
            Caption = 'Comments';
        }
        field(14; "Picture"; Media)
        {
            DataClassification = CustomerContent;
            Caption = 'Picture';
        }
        field(15; "Item No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Item No.';
            TableRelation = Item;
        }
        field(16; "Serial No."; Code[50])
        {
            DataClassification = CustomerContent;
            Caption = 'Serial No.';
        }
        field(17; "Line No."; Integer)
        {

        }
        field(18; "Test Passed"; Boolean)
        { }
        field(19; "Test Description"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Quality Test".Description where("Test Code" = field("Test Code")));
        }
        field(20; "Mandatory"; Boolean)
        {

        }
        field(21; "Pass"; Boolean)
        {

        }
        field(22; "Fail"; Boolean)
        { }
        field(23; "Random Sample"; Integer)
        {
        }
        field(24; "Assignment No."; Code[20])
        {
        }
    }

    keys
    {
        key(PK; "Entry No.", "Line No.")
        {
            Clustered = true;
        }
        key(ProductionOrder; "Production Order No.", "Operation No.")
        {
        }
        key(TestCode; "Test Code")
        {
        }
    }

    trigger OnInsert()
    begin
        "Test Date" := WorkDate();
        "Test Time" := Time();
        "Tested By" := UserId();
    end;

    procedure SetTestResult(TestType: Option; PassFail: Option; Graded: Option; Measured: Decimal)
    begin
        "Result Type" := TestType;
        case TestType of
        // TestType::"Pass/Fail":
        //     "Pass/Fail Result" := PassFail;
        // TestType::Graded:
        //     "Graded Result" := Graded;
        // TestType::Measured:
        //     begin
        //         "Measured Value" := Measured;
        //         ValidateMeasuredValue();
        //     end;
        end;
    end;

    procedure validateResultvalues()
    var
        shoptimesheet: Record "Shop Time Sheet";
        qualitytest: Record "Quality Test result";
    begin
        qualitytest.SetRange("Entry No.", rec."Entry No.");
        if qualitytest.FindFirst() then begin
            repeat
                if qualitytest."Pass/Fail Result" = qualitytest."Pass/Fail Result"::Fail then begin
                    shoptimesheet.SetRange("Entry No.", qualitytest."Entry No.");
                    if shoptimesheet.FindFirst() then begin
                        if shoptimesheet."Serial No." <> '' then
                            shoptimesheet."Rejected Quantity" := 1;
                        shoptimesheet.Modify();
                    end;
                end;
            until qualitytest.Next() = 0;
        end;
    end;

    local procedure ValidateMeasuredValue()
    var
        QualityTest: Record "Quality Test";
    begin
        if not QualityTest.Get("Test Code") then
            exit;

        if (QualityTest."Min Value" <> 0) or (QualityTest."Max Value" <> 0) then
            "Within Tolerance" := ("Measured Value" >= QualityTest."Min Value") and
                                 ("Measured Value" <= QualityTest."Max Value");
    end;


}