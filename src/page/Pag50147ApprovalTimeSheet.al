page 50147 "Approval Time Sheet List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Shop Time Sheet";
    Caption = 'Approval Time Sheets';
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the time sheet entry number.';
                    trigger OnDrillDown()
                    var
                        myInt: Integer;
                        ShopTimeSheet: Record "Shop Time Sheet";
                        ShopTimeSheetCard: page "Shop Time Sheet Card";
                        ShopSeupTimeSheetCard: page "Shop Setup TimeSheet Card";
                        ShopActivityTimeSHeetCard: page "Shop Activity TimeSheet Card";

                    begin
                        ShopTimeSheet.Reset();
                        ShopTimeSheet.SetRange("Entry No.", rec."Entry No.");
                        if ShopTimeSheet.FindFirst() then begin
                            if ShopTimeSheet."Is Setup" then begin
                                ShopSeupTimeSheetCard.SetTableView(ShopTimeSheet);
                                ShopSeupTimeSheetCard.Run();
                            end else begin
                                if ShopTimeSheet."Is Activity" then begin
                                    ShopActivityTimeSheetCard.SetTableView(ShopTimeSheet);
                                    ShopActivityTimeSheetCard.Run();
                                end else begin
                                    ShopTimeSheetCard.SetTableView(ShopTimeSheet);
                                    ShopTimeSheetCard.Run();
                                end;
                            end;
                        end;
                    end;

                }
                field("Employee No."; Rec."Employee No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the employee number.';
                }
                field("Employee Name"; GetEmployeeName())
                {
                    ApplicationArea = All;
                    Caption = 'Employee Name';
                    ToolTip = 'Specifies the employee name.';
                }
                field("Production Order No."; Rec."Production Order No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the production order number.';
                }
                field("Operation No."; Rec."Operation No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the operation number.';
                }
                field("Work Center No."; Rec."Work Center No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the work center number.';
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the item being produced.';
                }

                field("Item Description"; Rec."Item Description")
                {
                    ToolTip = 'Specifies the value of the Item Description field.', Comment = '%';
                    ApplicationArea = All;
                }

                field("Serial No."; Rec."Serial No.")
                {
                    ToolTip = 'Specifies the value of the Serial No. field.', Comment = '%';
                }
                field("Activity Code"; Rec."Activity Code")
                {
                    ApplicationArea = all;

                }
                field("Activity Description"; Rec."Activity Description")
                {
                    ApplicationArea = all;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of this time entry.';
                }

                field("Setup Time"; Rec."Setup Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the setup time in hours.';
                }
                field("Run Time"; Rec."Run Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the run time in hours.';
                }
                field("Output Quantity"; Rec."Output Quantity")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the output quantity.';
                }
                field("Scrap Quantity"; Rec."Scrap Quantity")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the scrap quantity.';
                }
                field("Start Time"; Rec."Start Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when work started on this operation.';
                }
                field("End Time"; Rec."End Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when work ended on this operation.';
                }
            }
        }
        area(FactBoxes)
        {

            part(Components; "Component Tracking Factbox")
            {
                ApplicationArea = All;
                SubPageLink = "Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;
                ToolTip = 'Refresh the time sheet list.';

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                end;
            }
            action(ExportToExcel1)
            {
                ApplicationArea = All;
                Caption = 'Export to Excel';
                Image = ExportToExcel;
                ToolTip = 'Export the time sheet data to Excel.';

                trigger OnAction()
                begin
                    ExportToExcel();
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
                var
                    SelectedRecs: Record "Shop Time Sheet";
                begin
                    CurrPage.SetSelectionFilter(SelectedRecs);
                    if SelectedRecs.FindSet() then
                        repeat
                            SelectedRecs.CheckIfLastOperationWithSerail;
                            SelectedRecs.BatchPostTimeSheet();
                        until SelectedRecs.Next() = 0;
                    CurrPage.update(false);
                    Message('Time sheets posted successfully.');
                end;
            }

        }
        area(Navigation)
        {
            action(OpenProductionOrder)
            {
                ApplicationArea = All;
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
        }
    }
    trigger OnAfterGetCurrRecord()
    var
        Item: Record Item;
        myInt: Integer;
    begin
        ISSupervisor := CheckIfSupervisor;
        IsLastOperation := CheckIfLastOperation(Rec."Production Order No.");
    end;

    trigger OnOpenPage()
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        Filter: text;
        ShopFloorEmployee3: Record "Shop Floor Employee";
        ShopFloorEmployee2: Record "Shop Floor Employee";
        ShopEmployeeNo: Code[20];
    begin
        Filter := '';
        if ShopFloorEmployee.GetByUser(UserId()) then begin
            if ShopFloorEmployee3.GetByUser(UserId()) then begin
                if ShopFloorEmployee3."Active Employee user" <> '' then
                    if ShopFloorEmployee2.get(ShopFloorEmployee3."Active Employee user") then begin
                        ShopEmployeeNo := ShopFloorEmployee2."No.";
                    end
                    else begin
                        ShopEmployeeNo := ShopFloorEmployee."No.";
                    end;
            end;
            if ShopFloorEmployee."Role Type" = ShopFloorEmployee."Role Type"::"Team Leader" then begin
                ShopFloorEmployee1.SetRange(Supervisor, ShopEmployeeNo);
                if ShopFloorEmployee1.FindSet() then begin
                    repeat
                        if Filter = '' then
                            Filter := ShopFloorEmployee1."No."
                        else
                            Filter := Filter + '|' + ShopFloorEmployee1."No.";
                    until ShopFloorEmployee1.Next() = 0;
                end;
                rec.FilterGroup(2);
                rec.SetFilter("Employee No.", Filter);
                rec.SetRange(Status, rec.Status::Finished);
                rec.FilterGroup(0);


            end;
        end;
    end;

    local procedure GetEmployeeName(): Text
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.Get(Rec."Employee No.") then
            exit(ShopFloorEmployee.Name);
        exit('');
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

    local procedure ExportToExcel()
    var
        TempExcelBuffer: Record "Excel Buffer" temporary;
        ShopTimeSheet: Record "Shop Time Sheet";
    begin
        TempExcelBuffer.DeleteAll();

        TempExcelBuffer.NewRow();
        TempExcelBuffer.AddColumn('Employee No.', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Employee Name', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Production Order', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Operation No.', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Work Center', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Item No.', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Start Time', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('End Time', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Setup Time', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Run Time', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Output Qty', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Scrap Qty', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);

        ShopTimeSheet.Copy(Rec);
        if ShopTimeSheet.FindSet() then
            repeat
                TempExcelBuffer.NewRow();
                TempExcelBuffer.AddColumn(ShopTimeSheet."Employee No.", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(GetEmployeeName(), false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(ShopTimeSheet."Production Order No.", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(ShopTimeSheet."Operation No.", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(ShopTimeSheet."Work Center No.", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(ShopTimeSheet."Item No.", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
                TempExcelBuffer.AddColumn(ShopTimeSheet."Start Time", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Date);
                TempExcelBuffer.AddColumn(ShopTimeSheet."End Time", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Date);
                TempExcelBuffer.AddColumn(ShopTimeSheet."Setup Time", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Number);
                TempExcelBuffer.AddColumn(ShopTimeSheet."Run Time", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Number);
                TempExcelBuffer.AddColumn(ShopTimeSheet."Output Quantity", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Number);
                TempExcelBuffer.AddColumn(ShopTimeSheet."Scrap Quantity", false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Number);
            until ShopTimeSheet.Next() = 0;

        TempExcelBuffer.CreateNewBook('Time Sheets');
        TempExcelBuffer.WriteSheet('Time Sheet Data', CompanyName(), UserId());
        TempExcelBuffer.CloseBook();
        TempExcelBuffer.OpenExcel();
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
        Rec.Status := Rec.Status::Closed;
        Rec."End Time" := CurrentDateTime;
        rec."Posting Date" := Today;
        Rec.Modify();

        Message('Time sheet posted successfully.');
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

    local procedure CheckIfSupervisor(): Boolean
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then
            exit(ShopFloorEmployee."Role Type" = ShopFloorEmployee."Role Type"::"Team Leader");
        exit(false);
    end;

    var
        IsLastOperation: Boolean;
        ISSupervisor: Boolean;

}