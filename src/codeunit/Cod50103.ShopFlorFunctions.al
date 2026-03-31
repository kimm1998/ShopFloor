codeunit 50103 "Shop Floor Functions"
{
    Subtype = Install;
    procedure CreateNoSeries(SeriesCode: Code[20]; SeriesMask: Text[80]; StartingNo: Code[20]; IncrementBy: Integer; DefaultStartingNo: Code[20])
    var
        NoSeries: Record "No. Series";
        NoSeriesLine: Record "No. Series Line";
    begin
        if not NoSeries.Get(SeriesCode) then begin
            NoSeries.Init();
            NoSeries.Code := SeriesCode;
            NoSeries.Description := CopyStr(SeriesCode, 1, 50);
            NoSeries."Default Nos." := true;
            NoSeries."Manual Nos." := true;
            NoSeries.Insert();

            NoSeriesLine.Init();
            NoSeriesLine."Series Code" := SeriesCode;
            NoSeriesLine."Line No." := 10000;
            NoSeriesLine.Validate("Starting No.", StartingNo);
            NoSeriesLine.Validate("Ending No.", '');
            NoSeriesLine.Validate("Increment-by No.", IncrementBy);
            NoSeriesLine."Warning No." := '';
            NoSeriesLine."Last No. Used" := DefaultStartingNo;
            NoSeriesLine.Insert();
        end;
    end;

    procedure GenerateOutputJournal(var ItemJournal: Record "Item Journal Line"; var ProdOrder: Record "Production Order"; ShopTimeSheet: Record "Shop Time Sheet"; IsLastOperation: Boolean; Poutput: Boolean; IsAssembly: Boolean)
    var
        LineNo: Integer;
        ShopFloorSetup: Record "Manufacturing Setup";
    begin

        ItemJournal.Validate("Posting Date", Today);
        ItemJournal.Validate("Order No.", ProdOrder."No.");
        ItemJournal.validate("Item No.", ShopTimeSheet."Item No.");
        ItemJournal.Validate("Operation No.", ShopTimeSheet."Operation No.");
        ItemJournal.Validate("Location Code", ProdOrder."Location Code");
        ItemJournal.validate("Bin Code", ProdOrder."Bin Code");
        ItemJournal.validate("Line No.", GetLastOutputJournalLineNo);
        if Poutput then begin
            if ShopTimeSheet."Output Quantity" - ShopTimeSheet."Rejected Quantity" > 0 then begin
                ItemJournal.Validate("Output Quantity", ShopTimeSheet."Output Quantity" - ShopTimeSheet."Rejected Quantity");
                // if IsLastOperation then
                //     ItemJournal.Validate("ONT LP Result", not ShopTimeSheet."Add To License Plate");
            end;
        end
        else begin
            ItemJournal.Validate("Setup Time", ShopTimeSheet."Setup Time");
            if IsAssembly then
                ItemJournal.Validate("Run Time", ShopTimeSheet."Assembly Total Time")
            else
                ItemJournal.Validate("Run Time", ShopTimeSheet."Run Time");
        end;
        ItemJournal.Validate(SerialNo, ShopTimeSheet."Serial No.");
        ItemJournal.validate("Time Sheet No", ShopTimeSheet."Entry No.");
        ItemJournal.Validate("Shop Employee No", ShopTimeSheet."Employee No.");
        if IsLastOperation then
            ItemJournal.Validate("Serial No.", ShopTimeSheet."Serial No.");
        if IsLastOperation and ShopTimeSheet."Add To License Plate" then
            ItemJournal.Validate("LPM License Plate No.", ShopTimeSheet."License Plate");
        ItemJournal.Validate("Source Code", 'POINOUTJNL');
        ItemJournal.Insert();

    end;

    procedure InitOutputJournal(var ItemJournal: Record "Item Journal Line")
    var
        ItemJournalLine: Record "Item Journal Line";
    begin
        ItemJournal.Init();
        ItemJournal.validate("Journal Template Name", 'OUTPUT');
        ItemJournal.validate("Journal Batch Name", GetOutputJournalBatch());
        ItemJournal.Validate("Entry Type", ItemJournal."Entry Type"::Output);
        ItemJournal.validate("Line No.", GetLastOutputJournalLineNo);
    end;

    procedure PostOutputJournal(ProdOrderNo: Code[20])
    var
        ItemJournalLine: Record "Item Journal Line";
    begin
        ItemJournalLine.SetRange("Journal Template Name", 'OUTPUT');
        ItemJournalLine.SetRange("Journal Batch Name", GetOutputJournalBatch());
        ItemJournalLine.SetRange("Order Type", ItemJournalLine."Order Type"::Production);
        ItemJournalLine.SetRange("Order No.", ProdOrderNo);
        if ItemJournalLine.FindFirst() then
            ItemJournalLine.PostingItemJnlFromProduction(false);
    end;

    procedure GetLastOutputJournalLineNo() LastLineNo: Integer
    var
        ItemJournalLine: Record "Item Journal Line";
        ItemJournalTemplate: Record "Item Journal Template";
    begin
        ItemJournalLine.SetRange("Journal Template Name", 'OUTPUT');
        ItemJournalLine.SetRange("Journal Batch Name", GetOutputJournalBatch());

        if ItemJournalLine.FindLast() then
            LastLineNo := ItemJournalLine."Line No." + 10000
        else
            LastLineNo := 10000;

        exit(LastLineNo);
    end;

    procedure GetOutputJournalBatch() BatchName: Code[10]
    var
        ShopFloorSetup: Record "Shop Floor Setup";
    begin
        ShopFloorSetup.Get();
        exit(ShopFloorSetup."Output Journal Template Name");
    end;

    procedure InitConsumptionJournal(var ItemJournal: Record "Item Journal Line"; var LastLineNo: integer)
    begin
        ItemJournal.Init();
        ItemJournal.validate("Journal Template Name", 'CONSUMPTIO');
        ItemJournal.Validate("Source Code", 'CONSUMPJNL');
        ItemJournal.validate("Journal Batch Name", GetConsumptionJournalBatch());
        ItemJournal.Validate("Entry Type", ItemJournal."Entry Type"::Consumption);
        LastLineNo += 10000;
        ItemJournal.validate("Line No.", LastLineNo);
    end;

    procedure PostConsumptionJournal(ProdOrderNo: Code[20])
    var
        ItemJournalLine: Record "Item Journal Line";
    begin
        ItemJournalLine.SetRange("Journal Template Name", 'CONSUMPTIO');
        ItemJournalLine.SetRange("Journal Batch Name", GetConsumptionJournalBatch());
        ItemJournalLine.SetRange("Order Type", ItemJournalLine."Order Type"::Production);
        ItemJournalLine.SetRange("Order No.", ProdOrderNo);
        if ItemJournalLine.FindFirst() then
            ItemJournalLine.PostingItemJnlFromProduction(false);
    end;

    procedure CreateConsumption(var ShopComponentsTracking: Record "Shop Component Tracking"; ProdOrderNo: Code[20]; OrderLineNo: Integer)
    var
        ItemJournal: Record "Item Journal Line";
        LineNo: Integer;
    begin

        LineNo := GetLastConsumptionJournalLineNo;
        InitConsumptionJournal(ItemJournal, LineNo);

        ItemJournal.Validate("Posting Date", Today);
        ItemJournal.Validate("Order No.", ProdOrderNo);
        ItemJournal.Validate("Order Line No.", OrderLineNo);
        ItemJournal.Validate("Prod. Order Comp. Line No.", ShopComponentsTracking."Line No.");

        ItemJournal.validate("Item No.", ShopComponentsTracking."Item No.");
        ItemJournal.Validate("Serial No.", ShopComponentsTracking."Serial No.");
        ItemJournal.validate("Lot No.", ShopComponentsTracking."Lot No.");
        ItemJournal.Validate("Quantity", ShopComponentsTracking.Quantity);
        ItemJournal.Validate("Bin Code", ShopComponentsTracking."Bin Code");

        ItemJournal.Insert();
    end;

    procedure GetLastConsumptionJournalLineNo() LastLineNo: Integer
    var
        ItemJournalLine: Record "Item Journal Line";
        ItemJournalTemplate: Record "Item Journal Template";
    begin
        ItemJournalLine.SetRange("Journal Template Name", 'CONSUMPTIO');
        ItemJournalLine.SetRange("Journal Batch Name", GetOutputJournalBatch());

        if ItemJournalLine.FindLast() then
            LastLineNo := ItemJournalLine."Line No."
        else
            LastLineNo := 10000;

        exit(LastLineNo);
    end;

    procedure GetConsumptionJournalBatch(): Code[10]
    var
        ItemJournalBatch: Record "Item Journal Batch";
        ShopFloorSetup: Record "Shop Floor Setup";
        ItemJournalBatchName: code[10];
    begin
        ShopFloorSetup.Get();
        exit(ShopFloorSetup."Consumption Journal Batch Name");
    end;

    procedure FinishRouting(ShopTimeSheet: Record "Shop Time Sheet")
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        CapLedEntry: Record "Capacity Ledger Entry";
        ProdOrderLine: Record "Prod. Order Line";
        FinishedQuatity: Decimal;
        ProdQty: Decimal;
    begin
        if ProdOrderRoutingLine.Get(
                    ProdOrderRoutingLine.Status::Released,
                    ShopTimeSheet."Production Order No.",
                    ShopTimeSheet."Line No.",
                    ShopTimeSheet."Routing No.",
                    ShopTimeSheet."Operation No.") then;
        if ProdOrderRoutingLine."Routing Status" = ProdOrderRoutingLine."Routing Status"::"In Progress" then begin
            CapLedEntry.Reset();
            CapLedEntry.SetRange("Order No.", ShopTimeSheet."Production Order No.");
            CapLedEntry.SetRange("Order Type", CapLedEntry."Order Type"::Production);
            CapLedEntry.SetRange("Operation No.", ShopTimeSheet."Operation No.");
            if CapLedEntry.FindSet() then begin
                CapLedEntry.CalcSums("Output Quantity");
                FinishedQuatity := CapLedEntry."Output Quantity";
            end;
            ProdOrderLine.reset;
            ProdOrderLine.SetRange("Prod. Order No.", ShopTimeSheet."Production Order No.");
            ProdOrderLine.SetRange("Routing Reference No.", ShopTimeSheet."Line No.");
            ProdOrderLine.SetRange(Status, ProdOrderLine.Status::Released);
            if ProdOrderLine.FindFirst() then
                ProdQty := ProdOrderLine.Quantity;
            if FinishedQuatity >= ProdQty then begin
                ProdOrderRoutingLine."Routing Status" := ProdOrderRoutingLine."Routing Status"::Finished;
                ProdOrderRoutingLine.Modify();
            end;
        end;


    end;

    procedure CreateLedgerFromTimesheet(var ShopTimeSheet: Record "Shop Time Sheet")
    var
        Ledger: Record "ShopFloor Employee Ledgers";
        LastEntry: Record "ShopFloor Employee Ledgers";
        LastEntry1: Record "ShopFloor Employee Ledgers";
        StartDT: DateTime;
        TimeDiff: Duration;
        shopSetup: Record "Shop Floor Setup";
    begin
        shopSetup.get;
        LastEntry1.Reset();
        LastEntry1.SetRange("Employee No.", ShopTimeSheet."Employee No.");
        LastEntry1.SetRange("End Date Time", 0DT);
        if LastEntry1.FindFirst() then
            Error('There is already an open entry. Please clock out before clocking in again. entry no: %1', LastEntry1."Timesheet Entry No.");
        LastEntry.Reset();
        LastEntry.SetRange("Employee No.", ShopTimeSheet."Employee No.");
        LastEntry.SetCurrentKey("Entry No.");
        if LastEntry.FindLast() then begin
            TimeDiff := CurrentDateTime() - LastEntry."End Date Time";


            if TimeDiff <= (shopSetup."Time Between Shifts" * 60 * 60 * 1000) then
                StartDT := LastEntry."End Date Time"
            else
                StartDT := CurrentDateTime();
        end else
            StartDT := CurrentDateTime();

        Ledger.Init();
        Ledger."Employee No." := ShopTimeSheet."Employee No.";
        Ledger."Employee Name" := ShopTimeSheet."Employee Name";
        Ledger."Start Date Time" := StartDT;
        Ledger."Timesheet Entry No." := ShopTimeSheet."Entry No.";
        Ledger."Serial No." := ShopTimeSheet."Serial No.";
        Ledger."Production No." := ShopTimeSheet."Production Order No.";
        Ledger."Item No." := ShopTimeSheet."Item No.";

        Ledger.Insert(true);
    end;

    procedure CloseOpenLedger(EmployeeNo: Code[20]; TimesheetEntryNo: Integer)
    var
        Ledger: Record "ShopFloor Employee Ledgers";
    begin
        Ledger.Reset();
        Ledger.SetRange("Employee No.", EmployeeNo);
        Ledger.SetRange("Timesheet Entry No.", TimesheetEntryNo);
        Ledger.SetRange("End Date Time", 0DT);

        if Ledger.Findlast() then begin
            Ledger."End Date Time" := CurrentDateTime();
            Ledger.Modify(true);
        end;
    end;

    procedure deleteTimesheetComponents(TimesheetEntryNo: Integer)
    var
        ShopComponentTracking: Record "Shop Component Tracking";
    begin
        ShopComponentTracking.SetRange("Entry No.", TimesheetEntryNo);
        if ShopComponentTracking.FindSet() then
            repeat
                ShopComponentTracking.Delete();
            until ShopComponentTracking.Next() = 0;
    end;

    procedure CreateOperatorTimeSheet()
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ShopTimeSheet: Record "Shop Time Sheet";
        ShopTimeSheet1: Record "Shop Time Sheet";
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        ShopTimeSHeetCard: page "Shop Activity TimeSheet Card";
        ShopFloorSetup: Record "Shop Floor Setup";
        shopfloorActivity: Record "Shop Floor Activity";
    begin
        ShopFloorSetup.Get();
        if shopfloorActivity.Get(ShopFloorSetup."Operator Activity Code") then;
        if not ShopFloorEmployee.GetByUser(UserId()) then
            Error('No shop floor employee record found for current user.');

        ShopTimeSheet.Init();
        if ShopFloorEmployee."Active Employee user" <> '' then
            ShopTimeSheet."Employee No." := ShopFloorEmployee."Active Employee user"
        else
            ShopTimeSheet."Employee No." := ShopFloorEmployee."No.";
        if ShopFloorEmployee1.get(ShopFloorEmployee."Active Employee user") then
            ShopTimeSheet."Team Leader" := ShopFloorEmployee1."Team Leader";
        ShopTimeSheet."Activity Code" := shopfloorActivity.Code;
        ShopTimeSheet."Activity Description" := shopfloorActivity.Description;
        ShopTimeSheet."Start Time" := CurrentDateTime;
        ShopTimeSheet."Is Activity" := true;
        ShopTimeSheet.Status := ShopTimeSheet.Status::"In Progress";

        ShopTimeSheet.Insert(true);
        ShopTimeSHeetCard.SetRecord(ShopTimeSheet);
        ShopTimeSHeetCard."Clock In"();
        CreateLedgerFromTimesheet(ShopTimeSheet);
    end;

    procedure EndShift()
    var
        ShopTimeSheet: Record "Shop Time Sheet";
        shopSetup: Record "Shop Floor Setup";
        shopemployee: Record "Shop Floor Employee";
    begin
        shopSetup.get;
        if CheckIfEmployeeIsteamLeader(GetEmployeeNo()) then
            EndTeamShift()
        else
            EndOperatorShift();

    end;

    procedure GetEmployeeNo(): Code[20]
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then
            if ShopFloorEmployee."Active Employee user" <> '' then
                exit(ShopFloorEmployee."Active Employee user")
            else
                exit(ShopFloorEmployee."No.");
    end;

    local procedure EndOperatorShift()
    var
        ShopTimeSheet: Record "Shop Time Sheet";
        shopSetup: Record "Shop Floor Setup";
        shopemployee: Record "Shop Floor Employee";
    begin
        ShopTimeSheet.Reset();
        // ShopTimeSheet.SetRange("Is Activity", false);
        // ShopTimeSheet.SetRange("Is Setup", false);
        ShopTimeSheet.SetRange("Employee No.", GetEmployeeNo());
        ShopTimeSheet.SetRange(Status, ShopTimeSheet.Status::"In Progress");
        if ShopTimeSheet.FindSet() then begin
            repeat
                ShopTimeSheet."Clock Out"();
                ShopTimeSheet.CheckIfTestRequired1;
                ShopTimeSheet.CheckIfLastOperationWithSerail;
                ShopTimeSheet.CheckLPRequirment;
                ShopTimeSheet.PostTimeSheetOutput();

            until ShopTimeSheet.Next() = 0;
        end;
    end;

    local procedure EndTeamShift()
    var
        ShopTimeSheet: Record "Shop Time Sheet";
        shopSetup: Record "Shop Floor Setup";
        shopemployee: Record "Shop Floor Employee";
    begin
        ShopTimeSheet.Reset();
        // ShopTimeSheet.SetRange("Is Activity", false);
        // ShopTimeSheet.SetRange("Is Setup", false);
        ShopTimeSheet.SetRange("Team Leader", GetEmployeeNo());
        ShopTimeSheet.SetRange(Status, ShopTimeSheet.Status::"In Progress");
        if ShopTimeSheet.FindSet() then begin
            repeat
                ShopTimeSheet."Clock Out"();
                ShopTimeSheet.CheckIfTestRequired1;
                ShopTimeSheet.CheckIfLastOperationWithSerail;
                ShopTimeSheet.CheckLPRequirment;
                ShopTimeSheet.PostTimeSheetOutput();

            until ShopTimeSheet.Next() = 0;
        end;
    end;

    local procedure CheckIfEmployeeIsteamLeader(EmployeeNo: Code[20]) IsTeamLeader: Boolean
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        ShopFloorEmployee.SetRange("No.", EmployeeNo);
        if ShopFloorEmployee.FindFirst() then
            if ShopFloorEmployee."Role Type" = ShopFloorEmployee."Role Type"::"Team Leader" then
                exit(true)
            else
                exit(false);
    end;

}