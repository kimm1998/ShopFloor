table 50128 "Quality Test Result Header"
{
    DataClassification = CustomerContent;
    Caption = 'Quality Test Header';
    LookupPageId = "Quality Test List";
    DrillDownPageId = "Quality Test List";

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
        field(3; "Production Order Description"; Text[100])
        {
            Caption = 'Production Order Description';
            FieldClass = FlowField;
            CalcFormula = lookup("Production Order".Description where("No." = field("Production Order No.")));
            Editable = false;
        }
        field(4; "Operation No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Operation No.';
        }
        field(5; "Operation Description"; Text[100])
        {
            DataClassification = CustomerContent;
            Caption = 'Operation Description';
        }
        field(6; "Item No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Item No.';
            TableRelation = Item;
        }
        field(7; "Item Description"; Text[100])
        {
            Caption = 'Item Description';
            FieldClass = FlowField;
            CalcFormula = lookup(Item.Description where("No." = field("Item No.")));
            Editable = false;
        }
        field(8; "Test Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Test Date';
        }
        field(9; "Test Start Time"; Time)
        {
            DataClassification = CustomerContent;
            Caption = 'Test Start Time';
        }
        field(10; "Test End Time"; Time)
        {
            DataClassification = CustomerContent;
            Caption = 'Test End Time';
        }
        field(11; "Tested By"; Code[50])
        {
            DataClassification = EndUserIdentifiableInformation;
            Caption = 'Tested By';
            TableRelation = User."User Name";
            ValidateTableRelation = false;
        }
        field(12; "Supervisor"; Code[50])
        {
            DataClassification = EndUserIdentifiableInformation;
            Caption = 'Supervisor';
            TableRelation = User."User Name";
            ValidateTableRelation = false;
        }
        field(13; "Status"; Option)
        {
            DataClassification = CustomerContent;
            Caption = 'Status';
            OptionMembers = Open,"In Progress",Completed,Rejected;
            OptionCaption = 'Open,In Progress,Completed,Rejected';
        }
        field(14; "Overall Result"; Option)
        {
            DataClassification = CustomerContent;
            Caption = 'Overall Result';
            OptionMembers = Pass,Fail,"Needs Review";
            OptionCaption = 'Pass,Fail,Needs Review';
        }
        field(15; "Total Tests"; Integer)
        {
            Caption = 'Total Tests';
            FieldClass = FlowField;
            CalcFormula = count("Quality Test Result" where("Production Order No." = field("Production Order No."), "Operation No." = field("Operation No.")));
            Editable = false;
        }
        field(16; "Passed Tests"; Integer)
        {
            Caption = 'Passed Tests';
            FieldClass = FlowField;
            CalcFormula = count("Quality Test Result" where("Production Order No." = field("Production Order No."), "Operation No." = field("Operation No."), "Pass/Fail Result" = const(Pass)));
            Editable = false;
        }
        field(17; "Failed Tests"; Integer)
        {
            Caption = 'Failed Tests';
            FieldClass = FlowField;
            CalcFormula = count("Quality Test Result" where("Production Order No." = field("Production Order No."), "Operation No." = field("Operation No."), "Pass/Fail Result" = const(Fail)));
            Editable = false;
        }
        field(18; "Comments"; Text[250])
        {
            DataClassification = CustomerContent;
            Caption = 'Comments';
        }
        field(19; "Approved By"; Code[50])
        {
            DataClassification = EndUserIdentifiableInformation;
            Caption = 'Approved By';
            TableRelation = User."User Name";
            ValidateTableRelation = false;
        }
        field(20; "Approval Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Approval Date';
        }
        field(21; "Batch No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Batch No.';
        }
        field(22; "Work Center No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Work Center No.';
            TableRelation = "Work Center";
        }

        field(24; "Serial NO."; Code[50])
        {
        }
        field(25; "Assignment No."; Code[20])
        {

        }
        field(26; "Frequency %"; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Sampling Frequency %';
            MinValue = 0;
            MaxValue = 100;
            InitValue = 100;
        }
        field(27; "Test required"; Boolean)
        {

        }
        field(28; "Test Synced"; Boolean)
        {

        }
        field(29; "Test passed"; Boolean)
        {

        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(ProductionOrder; "Production Order No.", "Operation No.")
        {
        }
        key(Status; Status)
        {
        }
        key(TestDate; "Test Date")
        {
        }
    }

    trigger OnInsert()
    begin
    end;

    trigger OnModify()
    begin
        ValidateStatus();
    end;

    var


    local procedure ValidateStatus()
    begin
        // Add validation logic for status changes
        if (xRec.Status = Status::Completed) and (Status <> Status::Completed) then
            Error('Cannot change status from Completed');
    end;

    procedure UpdateOverallResult()
    var
        QualityTestResult: Record "Quality Test Result";
    begin
        QualityTestResult.SetRange("Production Order No.", "Production Order No.");
        QualityTestResult.SetRange("Operation No.", "Operation No.");

        if QualityTestResult.IsEmpty then begin
            "Overall Result" := "Overall Result"::"Needs Review";
            exit;
        end;

        QualityTestResult.SetRange("Pass/Fail Result", QualityTestResult."Pass/Fail Result"::Fail);
        if not QualityTestResult.IsEmpty then
            "Overall Result" := "Overall Result"::Fail
        else
            "Overall Result" := "Overall Result"::Pass;

        Modify();
    end;

    procedure CreateTestLines(AssignmentNo: Code[20]; IsFirstTime: Boolean)
    var
        QualityTestAssignmentLine: Record "Quality Test Assignment Lines";
        QualityTestResult: Record "Quality Test Result";
        QualityTest: Record "Quality Test";
        LineNo: Integer;
        RandomNo: Integer;
    begin
        if IsFirstTime then
            RandomNo := 0
        else
            RandomNo := Random(100);
        QualityTestResult.SetRange("Production Order No.", "Production Order No.");
        QualityTestResult.SetRange("Operation No.", "Operation No.");
        QualityTestResult.SetRange("Entry No.", "Entry No.");
        if not QualityTestResult.IsEmpty then
            Error('Test lines already exist for this quality test header.');
        if QualityTestResult.FindLast() then
            LineNo := QualityTestResult."Line No."
        else
            LineNo := 0;

        // Create test lines based on assignment lines
        QualityTestAssignmentLine.SetRange("Assignerment No.", AssignmentNo);
        QualityTestAssignmentLine.SetRange(Active, true);
        QualityTestAssignmentLine.SetFilter("Frequency %", '>%1', RandomNo);
        if QualityTestAssignmentLine.FindSet() then
            repeat
                if QualityTest.Get(QualityTestAssignmentLine."Test Code") then begin
                    LineNo += 10000;
                    QualityTestResult.Init();
                    QualityTestResult."Entry No." := rec."Entry No.";
                    QualityTestResult."Production Order No." := "Production Order No.";
                    QualityTestResult."Operation No." := "Operation No.";
                    QualityTestResult."Test Code" := QualityTestAssignmentLine."Test Code";
                    QualityTestResult."Assignment No." := AssignmentNo;
                    QualityTestResult."Item No." := "Item No.";
                    QualityTestResult."Test Code" := QualityTestAssignmentLine."Test Code";
                    QualityTestResult."Line No." := LineNo;
                    QualityTestResult.Mandatory := QualityTestAssignmentLine.Mandatory;
                    QualityTestResult."Random Sample" := RandomNo;
                    QualityTestResult.Insert();
                end;
            until QualityTestAssignmentLine.Next() = 0;
    end;

    procedure CreateTestLines(AssignmentNo: Code[20]; IsFirstTime: Boolean; ShopTimesheet: Record "Shop Time Sheet")
    var
        QualityTestAssignmentLine: Record "Quality Test Assignment Lines";
        QualityTestResult: Record "Quality Test Result";
        QualityTest: Record "Quality Test";
        LineNo: Integer;
        RandomNo: Integer;
    begin
        if IsFirstTime then
            RandomNo := 0
        else
            RandomNo := Random(100);
        QualityTestResult.SetRange("Production Order No.", ShopTimesheet."Production Order No.");
        QualityTestResult.SetRange("Operation No.", ShopTimesheet."Operation No.");
        QualityTestResult.SetRange("Entry No.", ShopTimesheet."Entry No.");
        if not QualityTestResult.IsEmpty then;
        // Error('Test lines already exist for this quality test header.');
        if QualityTestResult.FindLast() then
            LineNo := QualityTestResult."Line No."
        else
            LineNo := 0;

        // Create test lines based on assignment lines
        QualityTestAssignmentLine.SetRange("Assignerment No.", AssignmentNo);
        QualityTestAssignmentLine.SetRange(Active, true);
        QualityTestAssignmentLine.SetFilter("Frequency %", '>%1', RandomNo);
        if QualityTestAssignmentLine.FindSet() then
            repeat
                if QualityTest.Get(QualityTestAssignmentLine."Test Code") then begin
                    LineNo += 10000;
                    QualityTestResult.Init();
                    QualityTestResult."Entry No." := ShopTimesheet."Entry No.";
                    QualityTestResult."Production Order No." := ShopTimesheet."Production Order No.";
                    QualityTestResult."Operation No." := ShopTimesheet."Operation No.";
                    QualityTestResult."Assignment No." := AssignmentNo;
                    QualityTestResult."Test Code" := QualityTestAssignmentLine."Test Code";
                    QualityTestResult."Item No." := ShopTimesheet."Item No.";
                    QualityTestResult."Test Code" := QualityTestAssignmentLine."Test Code";
                    QualityTestResult."Line No." := LineNo;
                    QualityTestResult.Mandatory := QualityTestAssignmentLine.Mandatory;
                    QualityTestResult."Random Sample" := RandomNo;
                    QualityTestResult.Insert();
                end;
            until QualityTestAssignmentLine.Next() = 0;
    end;

    procedure IsTestRequired()
    var
        RequiredFreq: Decimal;
        TestNumber: Decimal;
        QualtyResultHeader: Record "Quality Test Result Header";
        QualtyResultHeader1: Record "Quality Test Result Header";
    begin
        RequiredFreq := 100 / Rec."Frequency %";
        QualtyResultHeader.Reset();
        QualtyResultHeader.SetRange("Production Order No.", Rec."Production Order No.");
        QualtyResultHeader.SetRange("Assignment No.", Rec."Assignment No.");
        QualtyResultHeader.SetRange("Operation No.", rec."Operation No.");
        QualtyResultHeader.SetRange("Test Synced", false);
        if QualtyResultHeader.FindSet() then
            TestNumber := QualtyResultHeader.Count;
        if TestNumber >= RequiredFreq then begin
            Rec."Test required" := true;
            rec.Modify();
            QualtyResultHeader1.Reset();
            QualtyResultHeader1.SetRange("Production Order No.", Rec."Production Order No.");
            QualtyResultHeader1.SetRange("Assignment No.", Rec."Assignment No.");
            QualtyResultHeader1.SetRange("Operation No.", rec."Operation No.");
            QualtyResultHeader1.SetRange("Test Synced", false);
            if QualtyResultHeader1.FindFirst() then begin
                repeat
                    QualtyResultHeader1."Test Synced" := true;
                    QualtyResultHeader1.Modify();
                until QualtyResultHeader1.Next() = 0;
            end;

        end;


    end;

}