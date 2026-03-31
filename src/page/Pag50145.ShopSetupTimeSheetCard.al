page 50145 "Shop Setup TimeSheet Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "Shop Time Sheet";
    Caption = 'Feuille de Temps';
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                    ToolTip = 'Specifies the time sheet entry number.';
                    Editable = false;
                    Visible = false;
                }
                field("Employee Name"; Rec."Employee Name")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                    ToolTip = 'Specifies the employee Name.';
                    Editable = false;
                }
                field("Production Order No."; Rec."Production Order No.")
                {
                    Importance = Promoted;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the production order number.';
                    Editable = false;
                    Visible = not rec."Is Activity";
                }
                field("Operation No."; Rec."Operation No.")
                {
                    Importance = Promoted;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the operation number.';
                    Editable = false;
                }
                field("Work Center No."; Rec."Work Center No.")
                {
                    Importance = Promoted;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the work center number.';
                    Editable = false;
                }
                field("Item No."; Rec."Item No.")
                {
                    Importance = Promoted;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the item being produced.';
                    Editable = false;
                }
                field("Activity Description"; Rec."Activity Description")
                {
                    Visible = ActivityVisiblilty;
                    Editable = false;
                    ToolTip = 'Specifies the value of the Activity Description field.', Comment = '%';
                }
            }



            group(Times)
            {
                Caption = 'Times';
                field("Setup Time"; Rec."Setup Time")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the setup time in min.';
                }
                field("Setup UOM"; Rec."Setup UOM")
                {
                    ApplicationArea = All;
                    Editable = false;
                }

                field("Total Time"; Rec."Total Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Calculated total time (setup + run) in min.';
                    Editable = false;
                }
                field("Start Time"; Rec."Start Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when work started on this operation.';
                    Editable = false;
                }
                field("End Time"; Rec."End Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when work ended on this operation.';
                    Visible = false;
                }
            }

        }
    }

    actions
    {
        area(Processing)
        {
            action(ClockIn)
            {
                ApplicationArea = All;
                Caption = 'Clock In';
                Image = Start;
                ToolTip = 'Start tracking time for this operation.';
                Visible = (Rec.Status = Rec.Status::"In Progress") and (ISClockedIn);
                PromotedCategory = Process;
                Promoted = true;


                trigger OnAction()
                var
                    TimeSheetLine: Record "Shop Time Sheet Line";
                    function: Codeunit "Shop Floor Functions";
                begin
                    TimeSheetLine.Init();
                    TimeSheetLine."Entry No." := Rec."Entry No.";
                    TimeSheetLine."Line No." := GetNextTimeLineNo();
                    TimeSheetLine."Time Type" := TimeSheetLine."Time Type"::Setup;
                    TimeSheetLine."Start Time" := CurrentDateTime;
                    TimeSheetLine.Insert(true);
                    ValidateStartTime;
                    function.CreateLedgerFromTimesheet(Rec);
                end;
            }

            action(ClockOut)
            {
                ApplicationArea = All;
                Caption = 'Clock Out';
                PromotedCategory = Process;
                Promoted = true;
                Image = Stop;
                ToolTip = 'Stop tracking time for this operation.';
                Visible = false;

                trigger OnAction()
                var
                    TimeSheetLine: Record "Shop Time Sheet Line";
                    function: Codeunit "Shop Floor Functions";
                begin
                    TimeSheetLine.SetRange("Entry No.", Rec."Entry No.");
                    TimeSheetLine.SetRange("End Time", 0DT);
                    if TimeSheetLine.FindFirst() then begin
                        TimeSheetLine."End Time" := CurrentDateTime;
                        if (TimeSheetLine."Time Type" = TimeSheetLine."Time Type"::Setup) then
                            TimeSheetLine.min := (TimeSheetLine."End Time" - TimeSheetLine."Start Time") / 60000;
                        TimeSheetLine.Modify();
                        UpdateTotalTimes();
                        function.CloseOpenLedger(rec."Employee No.", Rec."Entry No.");
                    end;
                end;
            }



            action(Post)
            {
                PromotedCategory = Process;
                Promoted = true;
                ApplicationArea = All;
                Caption = 'Finish';
                Image = Post;
                ToolTip = 'Finish the time sheet and production output.';
                Visible = (Rec.Status = Rec.Status::"In Progress");

                trigger OnAction()
                begin
                    Rec.Status := rec.Status::Finished;
                    rec.Modify();
                    CurrPage.Close();
                end;
            }
            action(Approve)
            {
                PromotedCategory = Process;
                Promoted = true;
                ApplicationArea = All;
                Caption = 'Approve';
                Image = Approve;
                ToolTip = 'Approve the time sheet and production output.';
                Visible = (Rec.Status = Rec.Status::Finished) and (ISSupervisor);

                trigger OnAction()
                begin
                    CheckIfLastOperationWithSerail;
                    PostTimeSheet();
                    CurrPage.Close();
                end;
            }
            action("Open Time details")
            {
                ApplicationArea = All;
                Image = OpenWorksheet;
                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()
                var
                    myInt: Integer;
                    ShopLines: page "Shop Time Sheet Lines";
                    ShopTimeSheetLine: Record "Shop Time Sheet Line";
                begin
                    ShopTimeSheetLine.SetRange("Entry No.", Rec."Entry No.");
                    ShopLines.SetTableView(ShopTimeSheetLine);
                    ShopLines.Editable(false);
                    ShopLines.RunModal();

                end;
            }






        }
    }
    var
        IsLastOperation: Boolean;
        IsItemSerialMandatory: Boolean;
        ISClockedIn: Boolean;
        ShopFloorEmployee: Record "Shop Floor Employee";
        ActivityVisiblilty: Boolean;
        SetupVisiblilty: Boolean;
        ISSupervisor: Boolean;

    trigger OnAfterGetCurrRecord()
    var
        Item: Record Item;
        myInt: Integer;
    begin
        IsLastOperation := CheckIfLastOperation(rec."Production Order No.");
        IsItemSerialMandatory := CheckifItemSerialMandatory();
        ISClockedIn := CheckIfClockIn;
        ActivityVisiblilty := rec."Is Activity";
        SetupVisiblilty := rec."Is setup";
        if ShopFloorEmployee.GetByUser(UserId()) then;
        ISSupervisor := CheckIfSupervisor;
    end;

    trigger OnAfterGetRecord()
    var
        myInt: Integer;
    begin
        ActivityVisiblilty := rec."Is Activity";
        SetupVisiblilty := rec."Is setup";
    end;

    trigger OnOpenPage()
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then;
        ActivityVisiblilty := rec."Is Activity";
    end;

    local procedure GetNextTimeLineNo(): Integer
    var
        TimeSheetLine: Record "Shop Time Sheet Line";
    begin
        TimeSheetLine.SetRange("Entry No.", Rec."Entry No.");
        if TimeSheetLine.FindLast() then
            exit(TimeSheetLine."Line No." + 10000);
        exit(10000);
    end;

    local procedure GetNextComponentLineNo(): Integer
    var
        ComponentTracking: Record "Shop Component Tracking";
    begin
        ComponentTracking.SetRange("Entry No.", Rec."Entry No.");
        if ComponentTracking.FindLast() then
            exit(ComponentTracking."Line No." + 10000);
        exit(10000);
    end;

    local procedure EnterSerialNumber(): Code[50]
    var
        InputDialog: Page "Input Dialog";
        SerialNo: Code[50];
    begin
        InputDialog.SetTitle('Scan Serial Number');
        InputDialog.SetDescription('Please scan or enter the component serial number:');
        InputDialog.SetText('');

        if InputDialog.RunModal() = ACTION::OK then
            exit(InputDialog.GetText());

        exit('');
    end;

    procedure MandatoryEnterSerialNumber(): Code[50]
    var
        InputDialog: Page "Input Dialog";
        SerialNo: Code[50];
    begin
        InputDialog.SetTitle('Scan Serial Number');
        InputDialog.SetDescription('Please scan or enter the component serial number:');
        InputDialog.SetText('');
        Commit();
        if InputDialog.RunModal() = ACTION::OK then
            SerialNo := InputDialog.GetText();
        if SerialNo = '' then
            exit;
        Rec."Serial No." := SerialNo;
        rec.Modify();
    end;

    local procedure GetComponentItemNo(): Code[20]
    var
        ProdOrderComponent: Record "Prod. Order Component";
    begin
        ProdOrderComponent.SetRange(Status, ProdOrderComponent.Status::Released);
        ProdOrderComponent.SetRange("Prod. Order No.", Rec."Production Order No.");
        if ProdOrderComponent.FindFirst() then
            exit(ProdOrderComponent."Item No.");
        exit('');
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

    local procedure CreateNewLicensePlateHeader()
    var
        LPHeader: Record "IWX LP Header";
        LPHeader1: Record "IWX LP Header";
        NoSeriesMgt: Codeunit "No. Series";
        LPNo: Code[20];
    begin
        LPHeader1.SetRange("ONT Source No", rec."Production Order No.");
        LPHeader1.SetRange("Item No.", Rec."Item No.");
        LPHeader1.SetRange(Active, true);
        if LPHeader1.FindFirst() then begin
            LPHeader1.Validate(Active, false);
            LPHeader1.Modify();
        end;
        LPNo := NoSeriesMgt.GetNextNo('LPM LP', WorkDate());
        LPHeader.Init();
        LPHeader."No." := LPNo;
        LPHeader."Item No." := Rec."Item No.";
        LPHeader.Description := Rec."Item Description";
        LPHeader."Source Document" := LPHeader."Source Document"::"Prod. Order";
        LPHeader."ONT Source No" := Rec."Production Order No.";
        LPHeader.Active := true;
        LPHeader.Insert();
        Message('License Plate %1 created for Item %2.', LPNo, rec."Item No.");
        CreateLicensePlateLineForItem(LPNo);
    end;

    local procedure CheckIfLastOperation(OrderNo: Code[20]): Boolean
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

    procedure CheckLPRequirment(): Boolean
    var
        Item: Record item;
    begin
        if CheckIfLastOperation(rec."Production Order No.") then begin
            if Item.get(rec."Item No.") then begin
                CreateLicensePlateLineForItem2;
            end;

        end;
    end;

    local procedure CheckIfLastOperationWithSerail()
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

    Local procedure CheckifSerialMandatory()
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

    Local procedure CheckifItemSerialMandatory(): Boolean
    var
        Itemtracking: Record "Item Tracking Code";
        Item: Record Item;
    begin
        if item.get(rec."Item No.") then begin
            if Itemtracking.get(Item."Item Tracking Code") then
                if Itemtracking."SN Manuf. Inbound Tracking" then
                    exit(false)
                else
                    exit(true)
            else
                exit(true)
        end;
    end;

    local procedure PostTimeSheet()
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ItemJournalLine: Record "Item Journal Line";
        ItemJournalLine1: Record "Item Journal Line";
        ItemJournalTemplate: Record "Item Journal Template";
        ItemJournalBatch: Record "Item Journal Batch";
        Functions: Codeunit "Shop Floor Functions";
        ProdOrder: Record "Production Order";
        ShopComponentsTracking: Record "Shop Component Tracking";
        WorkCenter: Record "Work Center";

    begin
        WorkCenter.Reset();
        WorkCenter.SetRange("No.", rec."Work Center No.");
        if WorkCenter.FindFirst() then;
        if ProdOrder.Get(ProdOrder.Status::Released, Rec."Production Order No.") then;
        ShopComponentsTracking.Reset();
        ShopComponentsTracking.SetRange("Entry No.", rec."Entry No.");
        Functions.InitOutputJournal(ItemJournalLine);
        Functions.GenerateOutputJournal(ItemJournalLine, ProdOrder, Rec, IsLastOperation, false, true);
        Functions.PostOutputJournal(rec."Production Order No.");

        Rec.Status := Rec.Status::"Closed";
        Rec."End Time" := CurrentDateTime;
        rec."Posting Date" := Today;
        Rec.Modify();

        Message('Time sheet posted successfully.');
    end;

    local procedure PostTimeSheetOutput()
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ItemJournalLine: Record "Item Journal Line";
        ItemJournalLine1: Record "Item Journal Line";
        ItemJournalTemplate: Record "Item Journal Template";
        ItemJournalBatch: Record "Item Journal Batch";
        Functions: Codeunit "Shop Floor Functions";
        ProdOrder: Record "Production Order";
        ShopComponentsTracking: Record "Shop Component Tracking";
        WorkCenter: Record "Work Center";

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
            Functions.GenerateOutputJournal(ItemJournalLine, ProdOrder, Rec, IsLastOperation, true, true);
            Functions.PostOutputJournal(rec."Production Order No.");
        end;

        Rec.Status := Rec.Status::Closed;
        Rec."End Time" := CurrentDateTime;
        rec."Posting Date" := Today;
        Rec.Modify();

        Message('Time sheet posted successfully.');
    end;

    local procedure CreateLicensePlateLineForItem(LPNo: code[20])
    var
        LPHeader: Record "IWX LP Header";
        LPLine: Record "IWX LP Line";
        Item: Record item;
        IsHandled: Boolean;
    begin
        LPLine.Init();
        LPLine."License Plate No." := LPNo;
        LPLine."Line No." := GetNextLPLineNo(LPNo);
        LPLine.Type := LPLine.Type::Item;
        LPLine."No." := rec."Item No.";
        LPLine.Description := rec."Item Description";
        LPLine.validate(Quantity, Rec."Output Quantity");
        LPLine.validate("Serial No.", rec."Serial No.");
        if item.get(rec."Item No.") then
            LPLine."Unit of Measure Code" := item."Base Unit of Measure";
        LPLine.Insert();
        Rec."License Plate" := LPNo;
        Rec.Modify();

        Message('License Plate Line created for Item %1 under License Plate %2.', Rec."Item No.", LPNo);
    end;

    local procedure CreateLicensePlateLineForItem2()
    var
        LPHeader: Record "IWX LP Header";
        LPLine: Record "IWX LP Line";
        IsHandled: Boolean;
    begin
        LPHeader.SetRange("Item No.", Rec."Item No.");
        LPHeader.SetRange("ONT Source No", rec."Production Order No.");
        LPHeader.SetRange(Active, true);
        if LPHeader.FindFirst() then begin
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
            Rec."License Plate" := LPHeader."No.";
            Rec.Modify();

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

    procedure ValidateStartTime()
    var
        TimeSheetLine1: Record "Shop Time Sheet Line";
    begin
        TimeSheetLine1.Reset();
        TimeSheetLine1.SetRange("Entry No.", rec."Entry No.");
        TimeSheetLine1.SetRange("Time Type", TimeSheetLine1."Time Type"::Run);
        if TimeSheetLine1.FindFirst() then
            Rec.Validate("Start Time", TimeSheetLine1."Start Time");
    end;

    Local procedure CheckIfClockIn(): Boolean;
    var
        TimeSheetLine1: Record "Shop Time Sheet Line";
    begin
        TimeSheetLine1.Reset();
        TimeSheetLine1.SetRange("Entry No.", rec."Entry No.");
        TimeSheetLine1.SetRange("Time Type", TimeSheetLine1."Time Type"::Setup);
        if TimeSheetLine1.FindLast() then begin
            if TimeSheetLine1."End Time" = 0DT then
                exit(false)
            else
                exit(true);
        end
        else
            exit(false);
    end;

    local procedure CheckIfSupervisor(): Boolean
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then
            exit(ShopFloorEmployee."Role Type" = ShopFloorEmployee."Role Type"::"Team Leader");
        exit(false);
    end;

    procedure "Clock In"()
    var
        TimeSheetLine: Record "Shop Time Sheet Line";
    begin
        TimeSheetLine.Init();
        TimeSheetLine."Entry No." := Rec."Entry No.";
        TimeSheetLine."Line No." := GetNextTimeLineNo();
        TimeSheetLine."Time Type" := TimeSheetLine."Time Type"::Setup;
        TimeSheetLine."Start Time" := CurrentDateTime;
        TimeSheetLine.Insert(true);
        ValidateStartTime;
    end;

}