page 50116 "ONT Shopfloor Dispatch List"
{
    Caption = 'Shopfloor Dispatch';
    PageType = List;
    SourceTable = "ONT Shopfloor Dispatch Buf";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = Tasks;
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Prod. Order No."; Rec."Prod. Order No.") { ApplicationArea = All; ToolTip = 'Production Order No.'; }
                field("Prod. Order Line No."; Rec."Prod. Order Line No.") { ApplicationArea = All; ToolTip = 'Production Order Line No.'; }
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field("Item Description"; Rec."Item Description") { ApplicationArea = All; }
                field("Quantity (Base)"; Rec."Quantity (Base)") { ApplicationArea = All; }
                field("Remaining Qty. (Base)"; Rec."Remaining Qty. (Base)") { ApplicationArea = All; }
                field("Operation No."; Rec."Operation No.") { ApplicationArea = All; }
                field("Operation Description"; Rec."Operation Description") { ApplicationArea = All; }
                field("Work/Machine Caption"; Rec."Work/Machine Caption") { ApplicationArea = All; }
                field("Work Center No."; Rec."Work Center No.") { ApplicationArea = All; }
                field("Machine Center No."; Rec."Machine Center No.") { ApplicationArea = All; }
                field("Starting Date-Time"; Rec."Starting Date-Time") { ApplicationArea = All; }
                field("Ending Date-Time"; Rec."Ending Date-Time") { ApplicationArea = All; }
                field("Due Date"; Rec."Due Date") { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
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
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshData)
            {
                Caption = 'Load/Refresh';
                Image = Refresh;
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()
                begin
                    LoadData();
                end;
            }
        }
    }

    var
        Loader: Codeunit "ONT Shopfloor Dispatch Loader";

    trigger OnOpenPage()
    begin
        LoadData();
        SetView;
    end;

    local procedure LoadData()
    var
        ProdOrderNoFilter: Text;
        WorkCenterFilter: Text;
        MachineCenterFilter: Text;
    begin
        ProdOrderNoFilter := rec.GetFilter("Prod. Order No.");
        WorkCenterFilter := rec.GetFilter("Work Center No.");
        MachineCenterFilter := rec.GetFilter("Machine Center No.");

        Loader.Load(Rec, ProdOrderNoFilter, WorkCenterFilter, MachineCenterFilter);

        CurrPage.Update(false);
    end;

    Local procedure SetView()
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
        DispatchFilter: Text;
    begin
        if not ShopFloorEmployee.GetByUser(UserId()) then
            exit;
        DispatchFilter := GetShopFloorUserFilter(ShopFloorEmployee);
        rec.FilterGroup(2);
        Rec.SetView(DispatchFilter);
        rec.FilterGroup(0);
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
}
