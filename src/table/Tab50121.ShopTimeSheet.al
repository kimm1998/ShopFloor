table 50121 "Shop Time Sheet"
{
    DataClassification = CustomerContent;
    Caption = 'Shop Time Sheet';

    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(2; "Employee No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Employee No.';
            TableRelation = "Shop Floor Employee";
        }
        field(3; "Production Order No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Production Order No.';
            TableRelation = "Production Order"."No." where(Status = const(Released));
        }
        field(4; "Routing No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Routing No.';
        }
        field(5; "Operation No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Operation No.';
        }
        field(6; "Line No."; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Line No.';
        }
        field(7; "Work Center No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Work Center No.';
            TableRelation = "Work Center";
        }
        field(8; "Item No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Item No.';
            TableRelation = Item;
        }
        field(9; Status; Option)
        {
            DataClassification = CustomerContent;
            Caption = 'Status';
            OptionMembers = "In Progress","Finished","Closed";
            OptionCaption = 'In Progress,Finished,Closed';
        }
        field(10; "Start Time"; DateTime)
        {
            DataClassification = CustomerContent;
            Caption = 'Start Time';
        }
        field(11; "End Time"; DateTime)
        {
            DataClassification = CustomerContent;
            Caption = 'End Time';
        }
        field(12; "Output Quantity"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Output Quantity';
            MinValue = 0;
        }
        field(13; "Scrap Quantity"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Scrap Quantity';
            MinValue = 0;
        }
        field(14; "Scrap Reason Code"; Code[10])
        {
            DataClassification = CustomerContent;
            Caption = 'Scrap Reason Code';
        }
        field(15; "Production Order Quantity"; Decimal)
        {
            Caption = 'Production Order Quantity';
            FieldClass = FlowField;
            CalcFormula = lookup("Prod. Order Line".Quantity where("Line No." = field("Line No."), "Prod. Order No." = field("Production Order No."), Status = const(Released)));
        }
        field(16; "Received Quantity"; Decimal)
        {
            Caption = 'Received Quantity';
            FieldClass = FlowField;
            CalcFormula = sum("Capacity Ledger Entry"."Output Quantity" where("Order No." = field("Production Order No."), "Order Type" = filter(Production), "Operation No." = field("Previous Operation No.")));

        }
        field(17; "Finished Quantity"; Decimal)
        {
            Caption = 'Finished Quantity';
            FieldClass = FlowField;
            CalcFormula = sum("Capacity Ledger Entry"."Output Quantity" where("Order No." = field("Production Order No."), "Order Type" = filter(Production), "Operation No." = field("Operation No.")));
        }
        field(18; "Rejected Quantity"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Non Conformaty';
            MinValue = 0;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                if "Rejected Quantity" > "Output Quantity" then
                    Error('You can''t Reject More than %1', "Output Quantity");

            end;
        }
        field(19; "Setup Time"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Setup Time';
            DecimalPlaces = 0 : 5;
            MinValue = 0;
        }
        field(20; "Run Time"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Run Time (min)';
            DecimalPlaces = 0 : 5;
            MinValue = 0;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                CalcAssemblyTotalTime();
            end;
        }
        field(21; "Total Time"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("Shop Time Sheet Line".min where("Entry No." = field("Entry No.")));
            Caption = 'Total Time (min)';
            Editable = false;
        }
        field(22; "Item Description"; Text[100])
        {

        }
        field(23; "Createed From Dispatch"; Boolean)
        { }
        field(24; "Employee Name"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Shop Floor Employee".Name where("No." = field("Employee No.")));
        }
        field(27; "Serial No."; Code[50])
        {
            DataClassification = CustomerContent;
            Caption = 'Serial No.';
            trigger OnValidate()
            var
                ShopTimeSheet: Record "Shop Time Sheet";
                ErrorLbl: Label 'Serial No. %1 already exist for Entry No. %2';
            begin
                ShopTimeSheet.SetRange("Serial No.", "Serial No.");
                ShopTimeSheet.SetRange("Item No.", "Item No.");
                ShopTimeSheet.SetFilter("Operation No.", "Operation No.");
                ShopTimeSheet.SetFilter("Entry No.", '<>%1', "Entry No.");
                ShopTimeSheet.SetRange(Repaired, false);
                if ShopTimeSheet.FindFirst() then
                    Error(ErrorLbl, "Serial No.", ShopTimeSheet."Entry No.");
                if Rec."Serial No." <> '' then
                    ValidateNoSeries;
                UpdateTestSerialNo
            end;
        }
        field(28; "Is Activity"; Boolean)
        {

        }
        field(29; "Activity Code"; Code[20])
        { }
        field(30; "Activity Description"; Text[100])
        {

        }
        field(31; "License Plate"; code[20])
        { }
        field(32; "Item Model No"; code[20])
        { }
        field(33; "Test NO. Assigned"; Code[20])
        {
            trigger OnValidate()
            var
                myInt: Integer;
                QualityTestHeader: Record "Quality Test Result Header";
                IsFirstTime: Boolean;
            begin
                if xrec."Test NO. Assigned" = '' then
                    CreateQualityTestHeaderFromShopTimeSheet(rec, rec."Test NO. Assigned")
                else begin
                    rec.CalcFields("Finished Quantity");
                    IsFirstTime := (rec."Finished Quantity" = 0);
                    QualityTestHeader.CreateTestLines(rec."Test NO. Assigned", IsFirstTime, rec);

                end;
            end;

        }
        field(34; "User ID"; Code[50])
        {
            DataClassification = EndUserIdentifiableInformation;
            Caption = 'User ID';
            TableRelation = User."User Name";
            ValidateTableRelation = false;
        }
        field(35; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
        }
        field(36; "Previous Operation No."; Code[30])
        { }
        field(37; "Is Setup"; Boolean)
        {
        }
        field(38; "Setup UOM"; Code[20])
        {
            Caption = 'Setup Unit Of Measure';
        }
        field(39; "Is Assembly"; Boolean)
        {
        }
        field(40; "Assembly Run Time"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Run Time (min)';
            DecimalPlaces = 0 : 5;
            MinValue = 0;
            trigger OnValidate()
            var
                myInt: Integer;
            begin
            end;
        }
        field(41; "Assembly Total Time"; Decimal)
        {
            Caption = 'Total Time (min)';
            Editable = false;
        }
        field(42; "Add To License Plate"; Boolean)
        {
            InitValue = true;
        }
        field(43; "routing Link Code"; Code[20])
        { }
        field(44; Repaired; Boolean)
        { }
        field(45; "Qty on License Plate"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("IWX LP Line".Quantity where("License Plate No." = field("License Plate")));
        }
        field(46; "Team Leader"; Code[20])
        { }

    }



    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(Serail; "Serial No.")
        { }
        key(Employee; "Employee No.", "Start Time")
        {
        }
        key(ProductionOrder; "Production Order No.", "Routing No.", "Operation No.", "Line No.")
        {
        }

    }

    trigger OnInsert()
    var
        shoptime: code[20];
    begin

    end;

    trigger OnDelete()
    var
        function: Codeunit "Shop Floor Functions";
    begin
        function.CloseOpenLedger(rec."Employee No.", Rec."Entry No.");
        function.DeleteTimesheetComponents(Rec."Entry No.");
    end;



    procedure "Clock IN"()
    var
        TimeSheetLine: Record "Shop Time Sheet Line";
        function: Codeunit "Shop Floor Functions";
    begin
        TimeSheetLine.Init();
        TimeSheetLine."Entry No." := Rec."Entry No.";
        TimeSheetLine."Line No." := GetNextTimeLineNo();
        TimeSheetLine."Time Type" := TimeSheetLine."Time Type"::Run;
        TimeSheetLine."Start Time" := CurrentDateTime;
        TimeSheetLine.Insert(true);
        ValidateStartTime;
        function.CreateLedgerFromTimesheet(Rec);
    end;

    procedure "Clock Out"()
    var
        TimeSheetLine: Record "Shop Time Sheet Line";
        function: Codeunit "Shop Floor Functions";
    begin
        TimeSheetLine.SetRange("Entry No.", Rec."Entry No.");
        TimeSheetLine.SetRange("End Time", 0DT);
        if TimeSheetLine.FindFirst() then begin
            TimeSheetLine."End Time" := CurrentDateTime;
            TimeSheetLine.min := (TimeSheetLine."End Time" - TimeSheetLine."Start Time") / 60000;
            TimeSheetLine.Modify();
            UpdateTotalTimes();
            function.CloseOpenLedger(rec."Employee No.", Rec."Entry No.");
        end;
    end;

    procedure GetNextTimeLineNo(): Integer
    var
        TimeSheetLine: Record "Shop Time Sheet Line";
    begin
        TimeSheetLine.SetRange("Entry No.", Rec."Entry No.");
        if TimeSheetLine.FindLast() then
            exit(TimeSheetLine."Line No." + 10000);
        exit(10000);
    end;

    local procedure UpdateTotalTimes()
    var
        TimeSheetLine: Record "Shop Time Sheet Line";
        SetupTime: Decimal;
        RunTime: Decimal;
    begin
        TimeSheetLine.SetRange("Entry No.", Rec."Entry No.");

        TimeSheetLine.SetRange("Time Type", TimeSheetLine."Time Type"::Setup);
        if TimeSheetLine.FindSet() then
            repeat
                SetupTime += TimeSheetLine.min;
            until TimeSheetLine.Next() = 0;

        TimeSheetLine.SetRange("Time Type", TimeSheetLine."Time Type"::Run);
        if TimeSheetLine.FindSet() then
            repeat
                RunTime += TimeSheetLine.min;
            until TimeSheetLine.Next() = 0;

        Rec."Setup Time" := SetupTime;
        Rec.Validate("Run Time", RunTime);
        Rec.Modify();
    end;

    procedure CreateQualityTestHeaderFromShopTimeSheet(ShopTimeSheet: Record "Shop Time Sheet"; AssignmentNo: Code[20]): Code[20]
    var
        QualityTestHeader: Record "Quality Test Result Header";
        QualityTestSetup: Record "Shop Floor Setup";
        NoSeriesMgt: Codeunit "No. Series";
        QualtyAssignment: Record "Quality Test Assignment";
        IsFirstTime: Boolean;
    begin
        QualityTestHeader.Init();
        QualityTestSetup.Get();
        if QualtyAssignment.get(AssignmentNo) then;
        QualityTestHeader."Production Order No." := ShopTimeSheet."Production Order No.";
        QualityTestHeader."Operation No." := ShopTimeSheet."Operation No.";
        QualityTestHeader."Item No." := ShopTimeSheet."Item No.";
        QualityTestHeader."Work Center No." := ShopTimeSheet."Work Center No.";
        QualityTestHeader."Entry No." := ShopTimeSheet."Entry No.";
        QualityTestHeader.Status := QualityTestHeader.Status::Open;
        QualityTestHeader."Overall Result" := QualityTestHeader."Overall Result"::"Needs Review";
        QualityTestHeader."Serial NO." := ShopTimeSheet."Serial No.";
        QualityTestHeader."Assignment No." := ShopTimeSheet."Test NO. Assigned";


        QualityTestHeader.Insert(true);
        ShopTimeSheet.CalcFields("Finished Quantity");
        IsFirstTime := (ShopTimeSheet."Finished Quantity" = 0);
        QualityTestHeader.CreateTestLines(AssignmentNo, IsFirstTime);
    end;

    procedure ValidateStartTime()
    var
        TimeSheetLine1: Record "Shop Time Sheet Line";
    begin
        TimeSheetLine1.Reset();
        TimeSheetLine1.SetRange("Entry No.", rec."Entry No.");
        TimeSheetLine1.SetRange("Time Type", TimeSheetLine1."Time Type"::Run);
        if TimeSheetLine1.FindFirst() then begin
            Rec.Validate("Start Time", TimeSheetLine1."Start Time");
            Rec.Modify();
        end;
    end;

    procedure CheckIfLastOperationWithSerail()
    var
        ProOrderRoutingLine: Record "Prod. Order Routing Line";
    begin
        ProOrderRoutingLine.Reset();
        ProOrderRoutingLine.SetRange("Routing No.", Rec."Routing No.");
        ProOrderRoutingLine.SetRange("Routing Reference No.", rec."Line No.");
        ProOrderRoutingLine.SetRange(Status, ProOrderRoutingLine.Status::Released);
        ProOrderRoutingLine.SetRange("Prod. Order No.", Rec."Production Order No.");
        if ProOrderRoutingLine.FindLast() then begin
            if ProOrderRoutingLine."Operation No." = rec."Operation No." then begin
                CheckifSerialMandatory;
            end;

        end;


    end;

    procedure BatchPostTimeSheet()
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ItemJournalLine: Record "Item Journal Line";
        ItemJournalLine1: Record "Item Journal Line";
        ItemJournalTemplate: Record "Item Journal Template";
        ItemJournalBatch: Record "Item Journal Batch";
        Functions: Codeunit "Shop Floor Functions";
        ProdOrder: Record "Production Order";
        ShopSetup: Record "Shop Floor Setup";
        WorkCenter: Record "Work Center";
        ShopComponentsTracking: Record "Shop Component Tracking";
    begin
        WorkCenter.Reset();
        WorkCenter.SetRange("No.", rec."Work Center No.");
        if WorkCenter.FindFirst() then;
        ShopSetup.get;
        if (Rec."Activity Code" = ShopSetup."Production Activity Code") or (Rec."Activity Code" = ShopSetup."Setup Activity Code") then begin
            if ProdOrder.Get(ProdOrder.Status::Released, Rec."Production Order No.") then;
            ShopComponentsTracking.Reset();
            ShopComponentsTracking.SetRange("Entry No.", rec."Entry No.");
            Functions.InitOutputJournal(ItemJournalLine);
            IsLastOperation := false;
            IsLastOperation := CheckIfLastOperation(Rec."Production Order No.");
            Functions.GenerateOutputJournal(ItemJournalLine, ProdOrder, Rec, IsLastOperation, false, true);
            Functions.PostOutputJournal(rec."Production Order No.");
        end;
        Rec.Status := Rec.Status::Closed;
        Rec."End Time" := CurrentDateTime;
        rec."Posting Date" := Today;
        Rec.Modify();




    end;

    procedure CheckifSerialMandatory()
    var
        Itemtracking: Record "Item Tracking Code";
        Item: Record Item;
    begin
        if item.get(rec."Item No.") then begin
            if Itemtracking.get(Item."Item Tracking Code") then
                if Itemtracking."SN Manuf. Inbound Tracking" then
                    if not rec."Is Setup" then
                        rec.TestField("Serial No.");
        end;
    end;

    procedure CheckIfLastOperation(OrderNo: Code[20]): Boolean
    var
        ProOrderRoutingLine: Record "Prod. Order Routing Line";
        ProdOrder: Record "Production Order";
    begin
        ProdOrder.Reset();
        ProdOrder.SetRange("No.", OrderNo);
        if ProdOrder.FindFirst() then;
        ProOrderRoutingLine.Reset();
        ProOrderRoutingLine.SetRange("Routing No.", Rec."Routing No.");
        if ProdOrder."Source Type" <> ProdOrder."Source Type"::Family then
            ProOrderRoutingLine.SetRange("Routing Reference No.", rec."Line No.");
        ProOrderRoutingLine.SetRange(Status, ProOrderRoutingLine.Status::Released);
        ProOrderRoutingLine.SetRange("Prod. Order No.", Rec."Production Order No.");
        if ProOrderRoutingLine.FindLast() then begin
            if ProOrderRoutingLine."Operation No." = rec."Operation No." then begin
                exit(true);
            end;

        end;
    end;


    // procedure CalcAssemblyTotalTime()
    // var
    //     Count: Integer;
    //     ShopEmployee: Record "Shop Floor Employee";
    //     ShopEmployee1: Record "Shop Floor Employee";
    //     assemblyWorkerLine: Record "Assembly Workers Lines";
    //     workCenter: Record "Work Center";

    // begin
    //     Count := 1;
    //     ShopEmployee.Reset();
    //     ShopEmployee.SetRange("Team Leader", rec."Employee No.");
    //     if ShopEmployee.FindSet() then begin
    //         repeat
    //             count += 1;
    //         until ShopEmployee.next = 0;
    //     end;
    //     rec."Assembly Total Time" := Rec."Run Time" * Count;
    // end;
    procedure CalcAssemblyTotalTime()
    var
        Count: Integer;
        ShopEmployee: Record "Shop Floor Employee";
        ShopEmployee1: Record "Shop Floor Employee";
        assemblyWorkerLine: Record "Assembly Workers Lines";
        workCenter: Record "Work Center";
        shoptimesheet: Record "Shop Time Sheet";

    begin
        Count := 1;
        shoptimesheet.Reset();
        shoptimesheet.SetRange("Team Leader", rec."Employee No.");
        if shoptimesheet.FindSet() then begin
            repeat
                count += 1;
            until shoptimesheet.next = 0;
        end;
        rec."Assembly Total Time" := Rec."Run Time" * Count;
    end;

    procedure ValidateNoSeries()
    var
        Item: Record Item;
        NoSeriesLine: Record "No. Series Line";
        NoSeriesMgt: Codeunit "No. Series";
        IsValid: Boolean;
    begin
        if Item.Get(rec."Item No.") then begin
            if Item."Serial Nos." = '' then
                exit;
            IsValid := false;
            NoSeriesLine.Reset();
            NoSeriesLine.SetRange("Series Code", Item."Serial Nos.");
            if NoSeriesLine.FindLast() then begin
                if ("Serial No." >= NoSeriesLine."Starting No.") and
                   ("Serial No." <= NoSeriesLine."Ending No.") then begin
                    IsValid := true;
                end;
            end;

            if not IsValid then
                Error('Serial Number %1 is not valid for the series %2 of Item %3',
                      "Serial No.", Item."Serial Nos.", Item."No.");
        end;
    end;

    procedure CheckIfTestRequired1()
    var
        QualtyResultHeader: Record "Quality Test Result Header";
        QualityResult: Record "Quality Test Result";
    begin
        QualtyResultHeader.Reset();
        QualtyResultHeader.SetRange("Entry No.", rec."Entry No.");
        if QualtyResultHeader.FindFirst() then begin
            QualityResult.SetRange("Entry No.", QualtyResultHeader."Entry No.");
            QualityResult.SetRange(Mandatory, true);
            if QualityResult.FindFirst() then begin
                repeat
                    if (QualityResult."Pass/Fail Result" = QualityResult."Pass/Fail Result"::" ") then
                        Error('This Item Did not Run the test');
                until QualityResult.next = 0;
            end;
        end;

    end;

    procedure PostTimeSheetOutput()
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ItemJournalLine: Record "Item Journal Line";
        ItemJournalLine1: Record "Item Journal Line";
        ItemJournalTemplate: Record "Item Journal Template";
        ItemJournalBatch: Record "Item Journal Batch";
        Functions: Codeunit "Shop Floor Functions";
        ProdOrder: Record "Production Order";
        WorkCenter: Record "Work Center";
        ShopComponentsTracking: Record "Shop Component Tracking";
    begin
        WorkCenter.Reset();
        WorkCenter.SetRange("No.", rec."Work Center No.");
        if WorkCenter.FindFirst() then;
        if ProdOrder.Get(ProdOrder.Status::Released, Rec."Production Order No.") then;
        ShopComponentsTracking.Reset();
        ShopComponentsTracking.SetRange("Entry No.", rec."Entry No.");
        if ShopComponentsTracking.FindSet() then begin
            repeat
                Functions.CreateConsumption(ShopComponentsTracking, rec."Production Order No.", rec."Line No.");
                Functions.PostConsumptionJournal(rec."Production Order No.");
            until ShopComponentsTracking.Next() = 0;
        end;
        if not rec."Is Activity" then begin
            Functions.InitOutputJournal(ItemJournalLine);
            IsLastOperation := false;
            IsLastOperation := CheckIfLastOperation(Rec."Production Order No.");
            Functions.GenerateOutputJournal(ItemJournalLine, ProdOrder, Rec, IsLastOperation, true, true);
            Functions.PostOutputJournal(rec."Production Order No.");
            Functions.FinishRouting(rec);
        end;
        Rec.Status := Rec.Status::Finished;
        Rec."End Time" := CurrentDateTime;
        rec."Posting Date" := Today;
        Rec.Modify();

        Message('Time sheet posted successfully.');
    end;

    procedure CheckLPRequirment(): Boolean
    var
        Item: Record item;
    begin
        if not rec."Is Setup" then begin
            if CheckIfLastOperation(Rec."Production Order No.") then begin
                if Item.get(rec."Item No.") then begin
                    if Item."Output to License Plate" then
                        CreateLicensePlateLineForItem2;
                end;

            end;
        end;
    end;

    procedure CreateLicensePlateLineForItem2()
    var
        LPHeader: Record "IWX LP Header";
        LPLine: Record "IWX LP Line";
        LPLine1: Record "IWX LP Line";
        IsHandled: Boolean;
    begin
        LPHeader.SetRange("Item No.", Rec."Item No.");
        LPHeader.SetRange("ONT Source No", rec."Production Order No.");
        LPHeader.SetRange(Active, true);
        if LPHeader.FindFirst() then begin
            LPLine1.Reset();
            LPLine1.SetRange("License Plate No.", LPHeader."No.");
            LPLine1.SetRange("Serial No.", rec."Serial No.");
            if LPLine1.FindFirst() then begin
                if LPLine1.Quantity = rec."Output Quantity" then
                    exit
                else begin
                    LPLine1.Quantity := rec."Output Quantity";
                    LPLine1.Modify();
                end;
            end
            else begin
                LPLine.Init();
                LPLine."License Plate No." := LPHeader."No.";
                LPLine."Line No." := GetNextLPLineNo(LPHeader."No.");
                LPLine.Type := LPLine.Type::Item;
                LPLine."No." := rec."Item No.";
                LPLine.Description := rec."Item Description";
                // LPLine."Source No" := LPHeader."ONT Source No";
                if Rec."Serial No." <> '' then
                    LPLine.Quantity := 1
                else
                    LPLine.Quantity := rec."Output Quantity";
                LPLine."Serial No." := rec."Serial No.";
                LPLine.Insert();
                LPLine.Quantity := 1;
                Rec.Modify();
            end;

            Message('License Plate Line created for Item %1 under License Plate %2.', Rec."Item No.", LPHeader."No.");
        end
        else
            Error('There is no active license Plate for the Item, Please Create one');
    end;

    local procedure GetNextLPLineNo(LPNo: Code[20]): Integer
    var
        LPLine: Record "IWX LP Line";
    begin
        LPLine.SetRange("License Plate No.", LPNo);
        if LPLine.FindLast() then
            exit(LPLine."Line No." + 10000)
        else
            exit(10000);
    end;

    local procedure UpdateTestSerialNo()
    var
        QualityTestResultHeader: Record "Quality Test Result Header";
    begin
        QualityTestResultHeader.Reset();
        QualityTestResultHeader.SetRange("Entry No.", Rec."Entry No.");
        if QualityTestResultHeader.FindFirst() then begin
            QualityTestResultHeader.Validate("Serial NO.", Rec."Serial No.");
            QualityTestResultHeader.Modify();
        end;
    end;


    var
        IsLastOperation: Boolean;
}