page 50120 "Dispatch List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Dispatch List Line";
    Caption = 'Dispatch List';
    Editable = false;
    RefreshOnActivate = true;
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            group(scanner)
            {
                usercontrol(MyTextBox; "TextboxControl")
                {
                    ApplicationArea = All;

                    trigger OnFocusOut(Value: Text)
                    var
                        ShopTimeSheet: Record "Shop Time Sheet";
                        ComponentTracking: Record "Shop Component Tracking";
                        SerialNo: Code[50];
                    begin
                        SerialNo := Value;
                        if SerialNo = '' then
                            exit;
                        if TimeSheetExist1(ShopTimeSheet, SerialNo) then begin
                            OpenTimeSheet(ShopTimeSheet);
                            CurrPage.MyTextBox.refocusInput();
                        end
                        else begin
                            StartOperationtemp(SerialNo);
                            CurrPage.MyTextBox.refocusInput();
                        end;
                    end;
                }

            }
            repeater(Group)
            {
                field("Production Order No."; Rec."Production Order No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the production order number.';
                    StyleExpr = StatusStyle;
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the item being produced.';
                }
                field("Item Description"; Rec."Item Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the item description.';
                }
                field("Operation No."; Rec."Operation No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the operation number.';
                }
                field("Operation Description"; Rec."Operation Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the operation description.';
                }
                field("Work Center No."; Rec."Work Center No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the work center where this operation should be performed.';
                }
                field("Work Center Name"; Rec."Work Center Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the work center name.';
                }
                field("Quantity"; Rec."Quantity")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the quantity to produce.';
                }
                field("Remaining Quantity"; Rec."Remaining Quantity")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the remaining quantity to complete.';
                }
                field("Status"; Rec."Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of this operation.';
                }
                field("Start Date"; Rec."Start Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the planned start date.';
                }
                field("Due Date"; Rec."Due Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the planned due date.';
                }
                field("Priority"; Rec."Priority")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the priority of this order (lower numbers = higher priority).';
                }
                field("Production Order Quantity"; Rec."Production Order Quantity")
                {
                    ToolTip = 'Specifies the original production order quantity.';
                }
                field("Received Quantity"; Rec."Received Quantity")
                {
                    ToolTip = 'Specifies the quantity received from previous operation.';
                }
                field("Finished Quantity"; Rec."Finished Quantity")
                {
                    ToolTip = 'Enter the quantity successfully finished in this operation.';
                }
                field("Non-conformity total"; Rec."Non-conformity total")
                { }
            }
        }
        area(factboxes)
        {
            systempart(Control1900383207; Links)
            {
                ApplicationArea = RecordLinks;

            }
            systempart(Control1905767507; Notes)
            {
                ApplicationArea = Notes;
            }
            part("Rtng. Cmt. Factbox"; "Rtng. Cmt. Factbox")
            {
                ApplicationArea = All;
                SubPageLink = Status = filter('Released'),
                                  "Prod. Order No." = field("Production Order No."),
                                  "Routing Reference No." = field("Line No."),
                                  "Routing No." = field("Routing No."),
                                  "Operation No." = field("Operation No.");
            }
            part(Quatity; "Time Sheet Factbox")
            {
                ApplicationArea = All;
                SubPageLink = "Production Order No." = field("Production Order No."), "Operation No." = field("Operation No.");
            }
            part(sequenceFactbox; "Employee Sequence FactBox")
            {
                ApplicationArea = All;
                SubPageLink = "Employee No." = field("Employee no.");
            }
        }

    }

    actions
    {
        area(Processing)
        {
            action("Start Setup Time")
            {
                PromotedCategory = Process;
                Promoted = true;
                ApplicationArea = All;
                Caption = 'Start Setup Time';
                Image = Start;

                trigger OnAction()
                var
                    ProdOrderRoutingLine: Record "Prod. Order Routing Line";
                    ProdOrderRoutingLine1: Record "Prod. Order Routing Line";
                    DispatchSetup: page "Dispatch Setup Time";
                    ShopFloorEmployee: Record "Shop Floor Employee";
                    FiletManagment: Codeunit "ShopFloor User Filter Mngement";
                    DispatchLine: record "Dispatch List Line";
                    ShopTimeSHeetCard: page "Shop Setup TimeSheet Card";
                    ShopTimeSheet: Record "Shop Time Sheet";
                    ProdOrder: Record "Production Order";
                begin
                    ProdOrder.Reset();
                    ProdOrder.SetRange("No.", rec."Production Order No.");
                    if ProdOrder.FindFirst() then;
                    if not SetupTimeSheetExist(ShopTimeSheet) then begin
                        ProdOrderRoutingLine.Reset();
                        ProdOrderRoutingLine.SetRange("Prod. Order No.", Rec."Production Order No.");
                        ProdOrderRoutingLine.SetRange("Operation No.", Rec."Operation No.");
                        if ProdOrder."Source Type" <> ProdOrder."Source Type"::Family then
                            ProdOrderRoutingLine.SetRange("Routing Reference No.", rec."Line No.");
                        // ProdOrderRoutingLine.SetRange("Routing Reference No.", Rec."Line No.");
                        ProdOrderRoutingLine.SetRange("Routing No.", Rec."Routing No.");
                        ProdOrderRoutingLine.SetRange(Status, ProdOrderRoutingLine.Status::Released);
                        if ProdOrderRoutingLine.FindFirst() then begin
                            StartSetupActivity(ShopTimeSheet);
                        end

                    end;
                    ShopTimeSHeetCard.SetRecord(ShopTimeSheet);
                    ShopTimeSHeetCard."Clock IN"();
                    Commit();
                    // if ShopTimeSHeetCard.RunModal() = ACTION::OK then;
                    CurrPage.Close();
                    ForceScanner := false;

                end;
            }

            action("Start Operation")
            {
                ApplicationArea = All;
                Caption = 'Start Operation';
                Image = Start;
                ToolTip = 'Start working on the selected operation.';
                Promoted = true;
                PromotedCategory = Process;
                Visible = Not FirstOper;

                trigger OnAction()
                var
                    ShopTimeSheet: Record "Shop Time Sheet";
                begin
                    if TimeSheetExist(ShopTimeSheet, rec."Production Order No.") then
                        OpenTimeSheet(ShopTimeSheet)
                    else
                        StartOperation();
                end;
            }
            action("Shop Floor Activities")
            {
                PromotedCategory = Process;
                Promoted = true;
                ApplicationArea = All;
                Visible = true;
                Caption = 'Shop Floor Activities';
                Image = CheckList;
                RunObject = Page "Shop Floor Activities";
                RunPageLink = "Production Order Required" = const(false);
            }
            action("Complete Operation")
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                Caption = 'Complete Operation';
                Image = Complete;
                ToolTip = 'Mark the selected operation as complete.';
                Visible = false;

                trigger OnAction()
                begin
                    CompleteOperation();
                end;
            }

        }
        area(Navigation)
        {

            action(OpenProductionOrder)
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                Caption = 'Open Production Order';
                Image = OpenWorksheet;
                ToolTip = 'Open the production order for the selected line.';

                trigger OnAction()
                var
                    ProdOrder: Record "Production Order";
                begin
                    if ProdOrder.Get(ProdOrder.Status::Released, Rec."Production Order No.") then
                        Page.Run(Page::"Released Production Order", ProdOrder);
                end;
            }
            action("Scan Serial No.")
            {
                PromotedCategory = Process;
                Promoted = true;
                ApplicationArea = All;
                Caption = 'Scan Serial No.';
                Image = BarCode;
                Visible = false;

                trigger OnAction()
                var
                    ShopTimeSheet: Record "Shop Time Sheet";
                    ComponentTracking: Record "Shop Component Tracking";
                    SerialNo: Code[50];
                begin
                    SerialNo := EnterSerialNumber();
                    if SerialNo = '' then
                        exit;
                    if TimeSheetExist1(ShopTimeSheet, SerialNo) then
                        OpenTimeSheet(ShopTimeSheet)
                    else
                        StartOperationTemp(SerialNo);

                end;
            }
            action(Refresh)
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                Caption = 'Refresh';
                Image = Refresh;
                ToolTip = 'Refresh the dispatch list with current data.';

                trigger OnAction()
                begin
                    Loader.Load(Rec);
                    SetView;
                end;
            }
            action(addToSrquece)
            {
                ApplicationArea = all;
                Caption = 'Add to Sequence Jobs';
                Image = Add;
                ToolTip = 'Add the selected operation to employee sequence jobs.';
                PromotedCategory = Process;
                Promoted = true;
                trigger OnAction()
                var
                    EmployeeSequenceJobs: Record "Employee Sequence Jobs";
                    ShopFloorEmployee: Record "Shop Floor Employee";
                    FiletManagment: Codeunit "ShopFloor User Filter Mngement";
                begin
                    if not ShopFloorEmployee.GetByUser(UserId()) then
                        exit;
                    EmployeeSequenceJobs.Init();
                    if ShopFloorEmployee."Active Employee user" <> '' then
                        EmployeeSequenceJobs."Employee No." := ShopFloorEmployee."Active Employee user"
                    else
                        EmployeeSequenceJobs."Employee No." := ShopFloorEmployee."No.";
                    EmployeeSequenceJobs."Production Order No." := Rec."Production Order No.";
                    EmployeeSequenceJobs."Line No." := Rec."Line No.";
                    EmployeeSequenceJobs.Status := Rec.Status;
                    EmployeeSequenceJobs."Operation No." := Rec."Operation No.";
                    EmployeeSequenceJobs."Routing No." := Rec."Routing No.";
                    EmployeeSequenceJobs.sequence := EmployeeSequenceJobs.GetNextSequence();
                    EmployeeSequenceJobs."Due Date" := Rec."Due Date";
                    EmployeeSequenceJobs.Priority := Rec.Priority;
                    EmployeeSequenceJobs."Ending Date-Time" := rec."Ending Date-Time";
                    EmployeeSequenceJobs."Starting Date-Time" := rec."Starting Date-Time";
                    EmployeeSequenceJobs."Item Description" := rec."Item Description";
                    EmployeeSequenceJobs."Item No." := rec."Item No.";
                    EmployeeSequenceJobs."Operation Description" := rec."Operation Description";
                    EmployeeSequenceJobs."Work Center No." := rec."Work Center No.";
                    EmployeeSequenceJobs."Previous Operation No." := rec."Previous Operation No.";
                    EmployeeSequenceJobs.Quantity := rec.Quantity;
                    EmployeeSequenceJobs."Remaining Quantity" := rec."Remaining Quantity";
                    EmployeeSequenceJobs."Routing Link Code" := rec."Routing Link Code";
                    EmployeeSequenceJobs."Setup Time" := rec."Setup Time";
                    EmployeeSequenceJobs."Setup UOM" := rec."Setup UOM";
                    EmployeeSequenceJobs."Time Sheet Entry No." := rec."Time Sheet Entry No.";
                    EmployeeSequenceJobs."Start Date" := rec."Start Date";
                    EmployeeSequenceJobs."User ID" := rec."User ID";
                    EmployeeSequenceJobs.Insert();
                    CurrPage.Update();

                end;
            }
            action("Start sequence jobs")
            {
                ApplicationArea = all;
                Caption = 'Start Sequence Jobs';
                Image = Start;
                ToolTip = 'Start working on employee sequence jobs.';
                PromotedCategory = Process;
                Promoted = true;
                trigger OnAction()
                var
                    SequenceJobOperations: Codeunit "Sequence Job Operations";
                begin
                    SequenceJobOperations.UpdateEmployeeCurrentSequence();
                    SequenceJobOperations.StartOperation();
                    CurrPage.Update(false);
                end;
            }
            action(ClearSequenceJobs)
            {
                ApplicationArea = all;
                Caption = 'Clear Sequence Jobs';
                Image = Delete;
                ToolTip = 'Clear all employee sequence jobs.';
                PromotedCategory = Process;
                Promoted = true;
                trigger OnAction()
                var
                    EmployeeSequenceJobs: Record "Employee Sequence Jobs";
                    ShopFloorEmployee: Record "Shop Floor Employee";
                    ShopFloorEmployee1: Record "Shop Floor Employee";
                    ShopFloorEmployee2: Record "Shop Floor Employee";
                    FiletManagment: Codeunit "ShopFloor User Filter Mngement";
                    ShopEmployeeNo: code[20];

                begin
                    if ShopFloorEmployee.GetByUser(UserId()) then begin
                        if ShopFloorEmployee."Active Employee user" <> '' then
                            if ShopFloorEmployee1.get(ShopFloorEmployee."Active Employee user") then begin
                                ShopEmployeeNo := ShopFloorEmployee1."No.";
                            end
                            else begin
                                ShopEmployeeNo := ShopFloorEmployee."No.";
                            end;
                    end;
                    EmployeeSequenceJobs.SetRange("Employee No.", ShopEmployeeNo);
                    if EmployeeSequenceJobs.FindSet() then
                        repeat
                            EmployeeSequenceJobs.Delete();
                        until EmployeeSequenceJobs.Next() = 0;
                    if ShopFloorEmployee2.get(ShopEmployeeNo) then begin
                        ShopFloorEmployee2."Current Sequence" := 0;
                        ShopFloorEmployee2.Modify();
                    end;
                    CurrPage.Update();
                end;
            }



        }
    }

    trigger OnOpenPage()
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
        FiletManagment: Codeunit "ShopFloor User Filter Mngement";
        EmployeeSequenceJobs: Record "Employee Sequence Jobs";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        ShopFloorEmployee2: Record "Shop Floor Employee";
        ShopEmployeeNo: Code[20];
    begin
        if ShopFloorEmployee1.GetByUser(UserId()) then begin
            if ShopFloorEmployee1."Active Employee user" <> '' then
                if ShopFloorEmployee2.get(ShopFloorEmployee1."Active Employee user") then begin
                    ShopEmployeeNo := ShopFloorEmployee2."No.";
                end
                else begin
                    ShopEmployeeNo := ShopFloorEmployee."No.";
                end;
        end;

        Loader.Load(Rec);
        SetView;
        if not ShopFloorEmployee.GetByUser(UserId()) then
            exit;
        FiletManagment.ApplyDispatchListFilter(rec, ShopEmployeeNo);
        Rec.SetRange(Hide, false);
    end;



    trigger OnAfterGetCurrRecord()
    var
        myInt: Integer;
        WorkCenter: Record "Work Center";
    begin

        FirstOper := false;
        FirstOper := CheckIfNotFirstOperationItemScan();
        CheckIfLastOperation(rec."Production Order No.");
    end;

    procedure LoadDispatchList(var DispatchLine: Record "Dispatch List Line")
    var
        ProdOrderLine: Record "Prod. Order Line";
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        Item: Record Item;
        WorkCenter: Record "Work Center";
        ShopFloorEmployee: Record "Shop Floor Employee";
        DispatchFilter: Text;
        WorkCenterFilter: Text;
        IsHandled: Boolean;
    begin
        DispatchLine.DeleteAll();

        if not ShopFloorEmployee.GetByUser(UserId()) then
            exit;
        DispatchFilter := GetShopFloorUserFilter(ShopFloorEmployee);

        ProdOrderRoutingLine.SetView(DispatchFilter);
        ProdOrderRoutingLine.SetRange(Status, ProdOrderRoutingLine.Status::Released);
        ProdOrderRoutingLine.Setfilter("Routing Status", '<>%1', ProdOrderRoutingLine."Routing Status"::Finished);

        if ProdOrderRoutingLine.FindSet() then
            repeat
                ProdOrderLine.Reset();
                if ProdOrderLine.Get(ProdOrderRoutingLine.Status, ProdOrderRoutingLine."Prod. Order No.", ProdOrderRoutingLine."Routing Reference No.") then;
                DispatchLine.Init();
                DispatchLine."Production Order No." := ProdOrderRoutingLine."Prod. Order No.";
                DispatchLine."Line No." := ProdOrderRoutingLine."Routing Reference No.";
                DispatchLine."Item No." := ProdOrderLine."Item No.";

                if Item.Get(ProdOrderLine."Item No.") then
                    DispatchLine."Item Description" := Item.Description;

                DispatchLine."Routing No." := ProdOrderRoutingLine."Routing No.";
                DispatchLine."Operation No." := ProdOrderRoutingLine."Operation No.";
                DispatchLine."Operation Description" := ProdOrderRoutingLine.Description;
                DispatchLine."Work Center No." := ProdOrderRoutingLine."Work Center No.";
                DispatchLine.Status := ProdOrderRoutingLine."Routing Status";
                DispatchLine."Time Sheet Entry No." := ProdOrderRoutingLine."Time Sheet Entry No.";
                DispatchLine."Previous Operation No." := ProdOrderRoutingLine."Previous Operation No.";
                DispatchLine."Setup UOM" := ProdOrderRoutingLine."Setup Time Unit of Meas. Code";
                DispatchLine."Routing Link Code" := ProdOrderRoutingLine."Routing Link Code";

                if WorkCenter.Get(ProdOrderRoutingLine."Work Center No.") then
                    DispatchLine."Work Center Name" := WorkCenter.Name;

                DispatchLine.Quantity := ProdOrderLine.Quantity;
                DispatchLine."Remaining Quantity" := ProdOrderLine."Remaining Quantity";
                DispatchLine."Start Date" := ProdOrderRoutingLine."Starting Date";
                DispatchLine."Due Date" := ProdOrderRoutingLine."Ending Date";
                DispatchLine."User ID" := UserId;
                OnBeforeDispatchLineInsert(DispatchLine, ProdOrderRoutingLine, IsHandled);
                if not IsHandled then
                    DispatchLine.Insert();
            until ProdOrderRoutingLine.Next() = 0;
    end;

    Local procedure TimeSheetExist(var ShopTimeSheet: Record "Shop Time Sheet"; OrderNo: Code[20]): Boolean
    var
        ProdOrder: Record "Production Order";
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopEmployeeNo: code[20];
        ShopFloorEmployee1: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then begin
            if ShopFloorEmployee."Active Employee user" <> '' then
                if ShopFloorEmployee1.get(ShopFloorEmployee."Active Employee user") then begin
                    ShopEmployeeNo := ShopFloorEmployee1."No.";
                end
                else begin
                    ShopEmployeeNo := ShopFloorEmployee."No.";
                end;
        end;
        ProdOrder.Reset();
        ProdOrder.SetRange("No.", OrderNo);
        if ProdOrder.FindFirst() then begin

        end;
        ShopTimeSheet.Reset();
        ShopTimeSheet.SetRange("Production Order No.", Rec."Production Order No.");
        if ProdOrder."Source Type" <> ProdOrder."Source Type"::Family then
            ShopTimeSheet.SetRange("Line No.", rec."Line No.")
        else
            ShopTimeSheet.SetRange("Item No.", rec."Item No.");
        ShopTimeSheet.SetRange(Status, ShopTimeSheet.Status::"In Progress");
        ShopTimeSheet.setrange("Employee No.", ShopEmployeeNo);
        ShopTimeSheet.SetRange("Operation No.", rec."Operation No.");
        ShopTimeSheet.SetRange("Routing No.", Rec."Routing No.");
        ShopTimeSheet.SetRange("Serial No.", '');
        ShopTimeSheet.SetRange("Is Setup", false);
        if ShopTimeSheet.FindFirst() then
            exit(true);

    end;

    Local procedure TimeSheetExist1(var ShopTimeSheet: Record "Shop Time Sheet"; SerialNo: code[20]): Boolean
    var
    begin
        ShopTimeSheet.Reset();
        ShopTimeSheet.SetRange("Serial No.", SerialNo);
        ShopTimeSheet.SetRange(Status, ShopTimeSheet.Status::"In Progress");
        ShopTimeSheet.SetRange("Work Center No.", rec."Work Center No.");
        if ShopTimeSheet.FindFirst() then
            exit(true);

    end;

    local procedure OpenTimeSheet(var ShopTimeSheet: Record "Shop Time Sheet")
    var
        ShopTimeSHeetCard: page "Shop assembly Sheet Card";
        ShopAssemblySHeetCard: page "Shop assembly Sheet Card";
    begin
        if ShopTimeSheet."Is Assembly" then begin
            ShopAssemblySHeetCard.SetRecord(ShopTimeSheet);
            if ShopAssemblySHeetCard.RunModal() = Action::OK then;
        end
        else begin
            ShopTimeSHeetCard.SetRecord(ShopTimeSheet);
            if ShopTimeSHeetCard.RunModal() = Action::OK then;
        end;
        ForceScanner := false;

    end;

    local procedure StartOperation()
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ShopTimeSheet: Record "Shop Time Sheet";
        ShopTimeSheet1: Record "Shop Time Sheet";
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        // ShopTimeSHeetCard: page "Shop Time Sheet Card";
        ShopAssemblySHeetCard: page "Shop assembly Sheet Card";
        Item: Record Item;
        Itemtracking: Record "Item Tracking Code";
        QTManagment: Codeunit "Quality Test Management";
        ShopSetup: Record "Shop Floor Setup";
        TimeSheetLine: Record "Shop Time Sheet Line";
        ShopActivity: Record "Shop Floor Activity";
        WorkCenter: Record "Work Center";
        LPHeader: Record "IWX LP Header";
        LPNO: Code[20];
    begin

        ShopSetup.get;
        if ShopActivity.Get(ShopSetup."Production Activity Code") then;

        if not ShopFloorEmployee.GetByUser(UserId()) then
            Error('No shop floor employee record found for current user.');

        if ShopFloorEmployee1.get(ShopFloorEmployee."Active Employee user") then begin
            if ShopFloorEmployee1."Team Leader" <> '' then
                Error('You can''t Create a time sheet. please check with your supervisor.');
        end else
            If ShopFloorEmployee."Team Leader" <> '' then
                Error('You can''t Create a time sheet. please check with your supervisor.');
        rec.CalcFields(Rec."Production Order Quantity", rec."Finished Quantity", rec."Received Quantity");
        if not CheckIfFirstOperation(rec."Production Order No.") then
            if not (rec."Received Quantity" > rec."Finished Quantity") then
                Error('There is no available quatity received');
        WorkCenter.Reset();
        WorkCenter.SetRange("No.", rec."Work Center No.");
        if WorkCenter.FindFirst() then;
        ShopTimeSheet.Init();
        if ShopFloorEmployee."Active Employee user" <> '' then begin
            ShopTimeSheet."Employee No." := ShopFloorEmployee."Active Employee user";
            shopTimeSheet."Employee Name" := ShopFloorEmployee.name;
            ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
        end
        else begin
            ShopTimeSheet."Employee No." := ShopFloorEmployee."No.";
            shopTimeSheet."Employee Name" := ShopFloorEmployee1.Name;
            ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
        end;
        ShopTimeSheet."Production Order No." := Rec."Production Order No.";
        ShopTimeSheet."Routing No." := Rec."Routing No.";
        ShopTimeSheet."Operation No." := Rec."Operation No.";
        ShopTimeSheet."Line No." := Rec."Line No.";
        ShopTimeSheet."Work Center No." := Rec."Work Center No.";

        ShopTimeSheet."Item No." := Rec."Item No.";
        ShopTimeSheet.Status := ShopTimeSheet.Status::"In Progress";
        TimeSheetLine.Init();
        ShopTimeSheet."Item Description" := Rec."Item Description";
        ShopTimeSheet."Createed From Dispatch" := true;
        ShopTimeSheet."Previous Operation No." := rec."Previous Operation No.";
        ShopTimeSheet."Setup UOM" := Rec."Setup UOM";
        ShopTimeSheet."Activity Code" := ShopSetup."Production Activity Code";
        ShopTimeSheet."Activity Description" := ShopActivity.Description;
        ShopTimeSheet."routing Link Code" := rec."Routing Link Code";
        ShopTimeSheet."Is Assembly" := true;
        if item.get(rec."Item No.") then begin
            if Itemtracking.get(Item."Item Tracking Code") then
                if Itemtracking."SN Manuf. Inbound Tracking" then
                    ShopTimeSheet."Output Quantity" := 0;//output quatitiy is now 0
        end;
        ShopTimeSheet.Insert(true);
        LPHeader.Reset();
        LPHeader.SetRange("ONT Source No", ShopTimeSheet."Production Order No.");
        LPHeader.SetRange("Item No.", ShopTimeSheet."Item No.");
        LPHeader.SetRange(Active, true);
        if LPHeader.FindFirst() then begin
            LPNO := LPHeader."No.";
            ShopTimeSheet."License Plate" := LPNO;
            ShopTimeSheet.Modify();
        end;
        ShopTimeSheet."Clock IN"();

        ProdOrderRoutingLine.SetRange(Status, rec.Status);
        ProdOrderRoutingLine.SetRange("Prod. Order No.", rec."Production Order No.");
        ProdOrderRoutingLine.SetRange("Routing Reference No.", rec."Line No.");
        ProdOrderRoutingLine.SetRange("Routing No.", rec."Routing No.");
        ProdOrderRoutingLine.SetRange("Operation No.", rec."Operation No.");
        if ProdOrderRoutingLine.FindFirst() then begin
            ProdOrderRoutingLine."Time Sheet Entry No." := ShopTimeSheet."Entry No.";
            ProdOrderRoutingLine.Modify();
        end;
        QTManagment.AssignTestToSTS(ShopTimeSheet);
        CurrPage.Update(false);
        ShopSetup.get;
        CreateShopComponent(rec."Production Order No.", Rec."Line No.", ShopTimeSheet."Entry No.", rec."Routing Link Code");
        Commit();
        OpenTimeSheet(ShopTimeSheet);
        ForceScanner := false;
    end;


    local procedure StartSetupActivity(var ShopTimeSheet: Record "Shop Time Sheet")
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ShopTimeSheet1: Record "Shop Time Sheet";
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopTimeSHeetCard: page "Shop Setup TimeSheet Card";
        Item: Record Item;
        Itemtracking: Record "Item Tracking Code";
        QTManagment: Codeunit "Quality Test Management";
        ShopSetup: Record "Shop Floor Setup";
        ShopActivity: Record "Shop Floor Activity";
    begin

        if not ShopFloorEmployee.GetByUser(UserId()) then
            Error('No shop floor employee record found for current user.');
        ShopSetup.get;
        if ShopActivity.Get(ShopSetup."Setup Activity Code") then;


        ShopTimeSheet.Init();
        if ShopFloorEmployee."Active Employee user" <> '' then begin
            ShopTimeSheet."Employee No." := ShopFloorEmployee."Active Employee user";
            ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
        end
        else begin
            ShopTimeSheet."Employee No." := ShopFloorEmployee."No.";
            ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
        end;
        ShopTimeSheet."Activity Code" := ShopSetup."Setup Activity Code";
        ShopTimeSheet."Activity Description" := ShopActivity.Description;
        ShopTimeSheet."Is Activity" := true;
        ShopTimeSheet."Is Setup" := true;
        ShopTimeSheet."Production Order No." := Rec."Production Order No.";
        ShopTimeSheet."Routing No." := Rec."Routing No.";
        ShopTimeSheet."Operation No." := Rec."Operation No.";
        ShopTimeSheet."Line No." := Rec."Line No.";
        ShopTimeSheet."Work Center No." := Rec."Work Center No.";
        ShopTimeSheet.Status := ShopTimeSheet.Status::"In Progress";
        ShopTimeSheet."Item No." := rec."Item No.";
        ShopTimeSheet."Item Description" := rec."Item Description";
        ShopTimeSheet."Start Time" := CurrentDateTime;
        ShopTimeSheet."Setup UOM" := Rec."Setup UOM";
        ShopTimeSheet.Insert(true);
    end;

    local procedure StartAssemblyActivity(var ShopTimeSheet: Record "Shop Time Sheet")
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ShopTimeSheet1: Record "Shop Time Sheet";
        ShopFloorEmployee: Record "Shop Floor Employee";
        Item: Record Item;
        Itemtracking: Record "Item Tracking Code";
        QTManagment: Codeunit "Quality Test Management";
        ShopSetup: Record "Shop Floor Setup";
        ShopActivity: Record "Shop Floor Activity";
    begin

        if not ShopFloorEmployee.GetByUser(UserId()) then
            Error('No shop floor employee record found for current user.');
        ShopSetup.get;


        ShopTimeSheet.Init();
        if ShopFloorEmployee."Active Employee user" <> '' then begin
            ShopTimeSheet."Employee No." := ShopFloorEmployee."Active Employee user";
            ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
        end
        else begin
            ShopTimeSheet."Employee No." := ShopFloorEmployee."No.";
            ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
        end;
        // ShopTimeSheet."Activity Code" := ShopSetup."Assembly Activity Code";
        ShopTimeSheet."Activity Description" := ShopActivity.Description;
        ShopTimeSheet."Is Activity" := true;
        ShopTimeSheet."Is Assembly" := true;
        ShopTimeSheet."Work Center No." := Rec."Work Center No.";
        ShopTimeSheet.Status := ShopTimeSheet.Status::"In Progress";
        ShopTimeSheet."Start Time" := CurrentDateTime;
        ShopTimeSheet.Insert(true);
    end;

    Local procedure SetupTimeSheetExist(var ShopTimeSheet: Record "Shop Time Sheet"): Boolean
    var
    begin
        ShopTimeSheet.Reset();
        ShopTimeSheet.SetRange("Production Order No.", Rec."Production Order No.");
        ShopTimeSheet.SetRange("Line No.", rec."Line No.");
        ShopTimeSheet.SetRange(Status, ShopTimeSheet.Status::"In Progress");
        ShopTimeSheet.SetRange("Operation No.", rec."Operation No.");
        ShopTimeSheet.SetRange("Routing No.", Rec."Routing No.");
        ShopTimeSheet.SetRange("Is Setup", true);
        if ShopTimeSheet.FindFirst() then
            exit(true);
    end;

    Local procedure AssemblyTimeSheetExist(var ShopTimeSheet: Record "Shop Time Sheet"): Boolean
    var
    begin
        ShopTimeSheet.Reset();
        ShopTimeSheet.SetRange("Production Order No.", Rec."Production Order No.");
        ShopTimeSheet.SetRange("Line No.", rec."Line No.");
        ShopTimeSheet.SetRange(Status, ShopTimeSheet.Status::"In Progress");
        ShopTimeSheet.SetRange("Operation No.", rec."Operation No.");
        ShopTimeSheet.SetRange("Routing No.", Rec."Routing No.");
        ShopTimeSheet.SetRange("Is Assembly", true);
        if ShopTimeSheet.FindFirst() then
            exit(true);
    end;

    local procedure StartOperation(SerialNo: code[20])
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ShopTimeSheet: Record "Shop Time Sheet";
        ShopTimeSheet1: Record "Shop Time Sheet";
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopTimeSHeetCard: page "Shop Time Sheet Card";
        Item: Record Item;
        QTManagment: Codeunit "Quality Test Management";
        ShopSetup: Record "Shop Floor Setup";
        TimeSheetLine: Record "Shop Time Sheet Line";
        ShopActivity: Record "Shop Floor Activity";
        WorkCenter: Record "Work Center";
    begin

        ShopSetup.get;
        if ShopActivity.Get(ShopSetup."Production Activity Code") then;

        if not ShopFloorEmployee.GetByUser(UserId()) then
            Error('No shop floor employee record found for current user.');
        rec.CalcFields(Rec."Production Order Quantity", rec."Finished Quantity", rec."Received Quantity");
        if not CheckIfFirstOperation(rec."Production Order No.") then begin
            if not (rec."Received Quantity" > rec."Finished Quantity") then
                Error('There is no available quatity received');
            if not CheckIfSerialReceived(SerialNo) then
                Error('This Serial is not received yet');
        end;
        WorkCenter.Reset();
        WorkCenter.SetRange("No.", rec."Work Center No.");
        if WorkCenter.FindFirst() then;
        ShopTimeSheet.Init();
        if ShopFloorEmployee."Active Employee user" <> '' then begin
            ShopTimeSheet."Employee No." := ShopFloorEmployee."Active Employee user";
            ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
        end
        else begin
            ShopTimeSheet."Employee No." := ShopFloorEmployee."No.";
            ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
        end;
        ShopTimeSheet."Production Order No." := Rec."Production Order No.";
        ShopTimeSheet."Routing No." := Rec."Routing No.";
        ShopTimeSheet."Operation No." := Rec."Operation No.";
        ShopTimeSheet."Line No." := Rec."Line No.";
        ShopTimeSheet."Work Center No." := Rec."Work Center No.";

        ShopTimeSheet."Item No." := Rec."Item No.";
        ShopTimeSheet.Status := ShopTimeSheet.Status::"In Progress";
        ShopTimeSheet."Start Time" := CurrentDateTime;
        ShopTimeSheet."Item Description" := Rec."Item Description";
        ShopTimeSheet."Createed From Dispatch" := true;
        ShopTimeSheet."Output Quantity" := 0;//output quatitiy is now 0
        ShopTimeSheet."Serial No." := SerialNo;
        ShopTimeSheet."Previous Operation No." := rec."Previous Operation No.";
        ShopTimeSheet."Activity Code" := ShopSetup."Production Activity Code";
        ShopTimeSheet."Is Assembly" := true;
        ShopTimeSheet."Activity Description" := ShopActivity.Description;
        ShopTimeSheet."routing Link Code" := rec."Routing Link Code";
        ShopTimeSheet.Insert(true);
        ProdOrderRoutingLine.SetRange(Status, rec.Status);
        ProdOrderRoutingLine.SetRange("Prod. Order No.", rec."Production Order No.");
        ProdOrderRoutingLine.SetRange("Routing Reference No.", rec."Line No.");
        ProdOrderRoutingLine.SetRange("Routing No.", rec."Routing No.");
        ProdOrderRoutingLine.SetRange("Operation No.", rec."Operation No.");
        if ProdOrderRoutingLine.FindFirst() then begin
            ProdOrderRoutingLine."Time Sheet Entry No." := ShopTimeSheet."Entry No.";
            ProdOrderRoutingLine.Modify();
        end;
        QTManagment.AssignTestToSTS(ShopTimeSheet);
        CurrPage.Update(false);
        CreateShopComponent(rec."Production Order No.", Rec."Line No.", ShopTimeSheet."Entry No.", rec."Routing Link Code");

        Commit();
        OpenTimeSheet(ShopTimeSheet);
        ForceScanner := false;
    end;

    local procedure StartOperationTemp(SerialNo: code[20])
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ProdOrderRoutingLine1: Record "Prod. Order Routing Line";
        ShopTimeSheet: Record "Shop Time Sheet";
        ShopTimeSheet1: Record "Shop Time Sheet";
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopTimeSHeetCard: page "Shop Time Sheet Card";
        Item: Record Item;
        QTManagment: Codeunit "Quality Test Management";
        ShopSetup: Record "Shop Floor Setup";
        TimeSheetLine: Record "Shop Time Sheet Line";
        ShopActivity: Record "Shop Floor Activity";
        CapacityLedger: Record "Capacity Ledger Entry";
        LPHeader: Record "IWX LP Header";
        LPNO: Code[20];
    begin


        ShopSetup.get;
        if ShopActivity.Get(ShopSetup."Production Activity Code") then;

        if not ShopFloorEmployee.GetByUser(UserId()) then
            Error('No shop floor employee record found for current user.');
        if not CheckIfFirstOperation(rec."Production Order No.") then begin
            if not CheckIfSerialReceivedTemp(SerialNo, CapacityLedger) then
                Error('This Serial is not received yet');
        end
        else
            Error('You can''t Scan Serial No, on The first Operation.');

        if ProdOrderRoutingLine.Get(
                    ProdOrderRoutingLine.Status::Released,
                    CapacityLedger."Order No.",
                    CapacityLedger."Routing Reference No.",
                    CapacityLedger."Routing No.",
                    CapacityLedger."Operation No."
                    ) then;
        if ProdOrderRoutingLine1.Get(
        ProdOrderRoutingLine1.Status::Released,
        CapacityLedger."Order No.",
        CapacityLedger."Routing Reference No.",
        CapacityLedger."Routing No.",
        ProdOrderRoutingLine."Next Operation No."
        ) then;


        ShopTimeSheet.Init();
        if ShopFloorEmployee."Active Employee user" <> '' then
            ShopTimeSheet."Employee No." := ShopFloorEmployee."Active Employee user"
        else
            ShopTimeSheet."Employee No." := ShopFloorEmployee."No.";
        ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
        ShopTimeSheet."Production Order No." := CapacityLedger."Order No.";
        ShopTimeSheet."Routing No." := CapacityLedger."Routing No.";
        ShopTimeSheet."Operation No." := ProdOrderRoutingLine1."Operation No.";
        ShopTimeSheet."Line No." := CapacityLedger."Routing Reference No.";
        ShopTimeSheet."Work Center No." := ProdOrderRoutingLine1."Work Center No.";

        ShopTimeSheet."Item No." := CapacityLedger."Item No.";
        ShopTimeSheet.Status := ShopTimeSheet.Status::"In Progress";
        ShopTimeSheet."Start Time" := CurrentDateTime;
        if item.get(CapacityLedger."Item No.") then
            ShopTimeSheet."Item Description" := item."Description";
        ShopTimeSheet."Createed From Dispatch" := true;
        ShopTimeSheet."Output Quantity" := 0;//output quatitiy is now 0
        ShopTimeSheet.validate("Serial No.", SerialNo);
        ShopTimeSheet."Previous Operation No." := CapacityLedger."Operation No.";
        ShopTimeSheet."Activity Code" := ShopSetup."Production Activity Code";
        ShopTimeSheet."Activity Description" := ShopActivity.Description;
        ShopTimeSheet."routing Link Code" := ProdOrderRoutingLine1."Routing Link Code";
        ShopTimeSheet.Insert(true);
        LPHeader.Reset();
        LPHeader.SetRange("ONT Source No", ShopTimeSheet."Production Order No.");
        LPHeader.SetRange("Item No.", ShopTimeSheet."Item No.");
        LPHeader.SetRange(Active, true);
        if LPHeader.FindFirst() then begin
            LPNO := LPHeader."No.";
            ShopTimeSheet."License Plate" := LPNO;
            ShopTimeSheet.Modify();
        end;
        QTManagment.AssignTestToSTS(ShopTimeSheet);
        CurrPage.Update(false);
        ShopTimeSheet."Clock IN"();
        CreateShopComponent(rec."Production Order No.", Rec."Line No.", ShopTimeSheet."Entry No.", rec."Routing Link Code");
        Commit();
        OpenTimeSheet(ShopTimeSheet);
    end;

    local procedure CompleteOperation()
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ShopTimeSheet: Record "Shop Time Sheet";
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        ProdOrderRoutingLine.Get(
            ProdOrderRoutingLine.Status::Released,
            Rec."Production Order No.",
            Rec."Routing No.",
            Rec."Operation No.",
            Rec."Line No.");

        if not ShopFloorEmployee.GetByUser(UserId()) then
            Error('No shop floor employee record found for current user.');

        ShopTimeSheet.SetRange("Employee No.", ShopFloorEmployee."No.");
        ShopTimeSheet.SetRange("Production Order No.", Rec."Production Order No.");
        ShopTimeSheet.SetRange("Routing No.", Rec."Routing No.");
        ShopTimeSheet.SetRange("Operation No.", Rec."Operation No.");
        ShopTimeSheet.SetRange("Line No.", Rec."Line No.");
        ShopTimeSheet.SetRange(Status, ShopTimeSheet.Status::"In Progress");
        if ShopTimeSheet.FindFirst() then begin
            ShopTimeSheet."End Time" := CurrentDateTime;
            ShopTimeSheet.Status := ShopTimeSheet.Status::"Finished";
            ShopTimeSheet.Modify();
        end;

        ProdOrderRoutingLine.Modify();

        Rec.Delete();
    end;


    procedure CreateShopComponent(ProdOrderNo: Code[20]; ProdOrderLineNo: Integer; EntryNo: Integer; RoutingLinkCode: code[10])
    var
        ProdOrderComponent: Record "Prod. Order Component";
        ShopComponentTracking: Record "Shop Component Tracking";
        LineNo: Integer;
    begin
        ProdOrderComponent.SetRange("Prod. Order No.", ProdOrderNo);
        ProdOrderComponent.SetRange("Prod. Order Line No.", ProdOrderLineNo);
        ProdOrderComponent.SetRange(Status, ProdOrderComponent.Status::Released);
        ProdOrderComponent.Setfilter("Flushing Method", '%1|%2', ProdOrderComponent."Flushing Method"::Manual, ProdOrderComponent."Flushing Method"::"Pick + Manual");
        ProdOrderComponent.SetRange("Routing Link Code", RoutingLinkCode);

        if ProdOrderComponent.FindSet() then begin
            repeat
                ShopComponentTracking.Init();
                ShopComponentTracking."Entry No." := EntryNo;
                ShopComponentTracking."Line No." := ProdOrderComponent."Line No.";
                ShopComponentTracking."Item No." := ProdOrderComponent."Item No.";
                ShopComponentTracking.Quantity := ProdOrderComponent."Qty. per Unit of Measure";
                ShopComponentTracking."Bin Code" := ProdOrderComponent."Bin Code";

                if not ShopComponentTracking.Insert() then
                    ShopComponentTracking.Modify();

                LineNo += 10000;
            until ProdOrderComponent.Next() = 0;
        end;
    end;

    Procedure OpenScanner()
    var
        ShopTimeSheet: Record "Shop Time Sheet";
        ComponentTracking: Record "Shop Component Tracking";
        SerialNo: Code[50];
    begin
        SerialNo := EnterSerialNumber();
        if SerialNo = '' then
            exit;
        if TimeSheetExist1(ShopTimeSheet, SerialNo) then
            OpenTimeSheet(ShopTimeSheet)
        else
            StartOperationtemp(SerialNo);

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

    [IntegrationEvent(false, false)]
    local procedure OnBeforeDispatchLineInsert(var DispatchListLine: Record "Dispatch List Line"; ProdOrderRoutingLine: Record "Prod. Order Routing Line"; var IsHandled: Boolean)
    begin
    end;

    local procedure GetShopFloorUserFilter(ShopFloorEmployee: Record "Shop Floor Employee"): text[2048]
    var
        ShopFloorEmpGroup: Record "Shop Floor Employee Group";
    begin
        ShopFloorEmpGroup.Reset();
        if ShopFloorEmpGroup.Get(ShopFloorEmployee."Employee Group Code") then begin
            exit(ShopFloorEmpGroup."Dispatch Filter");
        end;

    end;

    procedure CheckIfSerialReceived(SerialNo: code[20]): Boolean
    var
        CapacityLedger: Record "Capacity Ledger Entry";
    begin
        CapacityLedger.Reset();
        CapacityLedger.SetRange("Order No.", rec."Production Order No.");
        CapacityLedger.SetRange("Order Type", CapacityLedger."Order Type"::Production);
        CapacityLedger.SetRange("Operation No.", rec."Previous Operation No.");
        CapacityLedger.SetRange(SerialNo, SerialNo);
        if CapacityLedger.FindFirst() then
            exit(true)
        else
            exit(false);
    end;

    procedure CheckIfSerialReceivedTemp(SerialNo: code[20]; var CapacityLedger: Record "Capacity Ledger Entry"): Boolean
    var

    begin
        CapacityLedger.Reset();
        CapacityLedger.SetRange("Order Type", CapacityLedger."Order Type"::Production);
        CapacityLedger.SetRange("Operation No.", rec."Previous Operation No.");
        CapacityLedger.SetRange(SerialNo, SerialNo);
        if CapacityLedger.FindFirst() then
            exit(true)
        else
            exit(false);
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

    local procedure CheckIfFirstOperation(OrderNo: Code[20]): Boolean
    var
        ProOrderRoutingLine: Record "Prod. Order Routing Line";
        ProdOrder: Record "Production Order";
    begin
        ProdOrder.Reset();
        ProdOrder.SetRange("No.", OrderNo);
        if ProdOrder.FindFirst() then begin

        end;
        ProOrderRoutingLine.Reset();
        ProOrderRoutingLine.SetRange("Routing No.", Rec."Routing No.");
        if ProdOrder."Source Type" <> ProdOrder."Source Type"::Family then
            ProOrderRoutingLine.SetRange("Routing Reference No.", rec."Line No.");
        ProOrderRoutingLine.SetRange(Status, ProOrderRoutingLine.Status::Released);
        ProOrderRoutingLine.SetRange("Prod. Order No.", Rec."Production Order No.");
        if ProOrderRoutingLine.FindFirst() then begin
            if ProOrderRoutingLine."Operation No." = rec."Operation No." then begin
                exit(true);
            end;

        end;


    end;

    local procedure CheckIfNotFirstOperationItemScan(): Boolean
    var
        ProOrderRoutingLine: Record "Prod. Order Routing Line";
        Itemtracking: Record "Item Tracking Code";
        item: Record Item;
    begin
        if item.get(rec."Item No.") then begin
            if Itemtracking.get(Item."Item Tracking Code") then
                if Itemtracking."SN Manuf. Inbound Tracking" then begin
                    ProOrderRoutingLine.Reset();
                    ProOrderRoutingLine.SetRange("Routing No.", Rec."Routing No.");
                    ProOrderRoutingLine.SetRange("Routing Reference No.", rec."Line No.");
                    ProOrderRoutingLine.SetRange(Status, ProOrderRoutingLine.Status::Released);
                    ProOrderRoutingLine.SetRange("Prod. Order No.", Rec."Production Order No.");
                    if ProOrderRoutingLine.FindFirst() then begin
                        if ProOrderRoutingLine."Operation No." <> rec."Operation No." then begin
                            exit(true);
                        end;

                    end;
                end;
        end;


    end;

    local procedure CheckIfAssemblyWorkCenter(): Boolean
    var
        ProOrderRoutingLine: Record "Prod. Order Routing Line";
        Itemtracking: Record "Item Tracking Code";
        item: Record Item;
    begin
        if item.get(rec."Item No.") then begin
            if Itemtracking.get(Item."Item Tracking Code") then
                if Itemtracking."SN Manuf. Inbound Tracking" then begin
                    ProOrderRoutingLine.Reset();
                    ProOrderRoutingLine.SetRange("Routing No.", Rec."Routing No.");
                    ProOrderRoutingLine.SetRange("Routing Reference No.", rec."Line No.");
                    ProOrderRoutingLine.SetRange(Status, ProOrderRoutingLine.Status::Released);
                    ProOrderRoutingLine.SetRange("Prod. Order No.", Rec."Production Order No.");
                    if ProOrderRoutingLine.FindFirst() then begin
                        if ProOrderRoutingLine."Operation No." <> rec."Operation No." then begin
                            exit(true);
                        end;

                    end;
                end;
        end;


    end;

    Local procedure SetView()
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        ShopFloorEmployee2: Record "Shop Floor Employee";
        ShopFloorEmployee3: Record "Shop Floor Employee";
        DispatchFilter: Text;
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then
            if ShopFloorEmployee1.GetByUser(UserId()) then begin
                if ShopFloorEmployee1."Active Employee user" <> '' then
                    if ShopFloorEmployee2.get(ShopFloorEmployee1."Active Employee user") then begin
                        ShopEmployeeNo := ShopFloorEmployee2."No.";
                    end
                    else begin
                        ShopEmployeeNo := ShopFloorEmployee."No.";
                    end;
            end;
        if ShopFloorEmployee3.get(ShopEmployeeNo) then begin
            DispatchFilter := GetShopFloorUserFilter(ShopFloorEmployee3);
            rec.FilterGroup(2);
            Rec.SetView(DispatchFilter);
            rec.FilterGroup(0);
        end;
    end;

    var
        StatusStyle: Text;
        PreviousRec: RecordId;
        ForceScanner: Boolean;
        Loader: Codeunit "ONT Shopfloor Dispatch Loader";
        FirstOper: Boolean;
        ShopEmployeeNo: Code[20];
}