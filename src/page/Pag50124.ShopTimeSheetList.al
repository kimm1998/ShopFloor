page 50124 "Shop Time Sheet List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Shop Time Sheet";
    Caption = 'Shop Floor Time Sheets';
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
                        ShopAssemblyTimeSheetCard: page "Shop Assembly Sheet Card";
                        ShopActivityTimeSHeetCard: page "Shop Activity TimeSheet Card";
                    begin
                        ShopTimeSheet.Reset();
                        ShopTimeSheet.SetRange("Entry No.", rec."Entry No.");
                        if ShopTimeSheet.FindFirst() then begin
                            if ShopTimeSheet."Is Assembly" then begin
                                ShopAssemblyTimeSheetCard.SetTableView(ShopTimeSheet);
                                ShopAssemblyTimeSheetCard.Run();
                            end else begin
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

    trigger OnOpenPage()
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then
            Rec.SetRange("Employee No.", ShopFloorEmployee."Active Employee user")
        else
            if not IsSupervisor() then
                Rec.SetFilter("Employee No.", '');
    end;

    local procedure GetEmployeeName(): Text
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.Get(Rec."Employee No.") then
            exit(ShopFloorEmployee.Name);
        exit('');
    end;

    local procedure IsSupervisor(): Boolean
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then
            exit(ShopFloorEmployee."Role Type" = ShopFloorEmployee."Role Type"::"Team Leader");
        exit(false);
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
}