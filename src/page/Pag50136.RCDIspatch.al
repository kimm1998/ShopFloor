page 50136 "Dispatch List RC"//to remove
{
    PageType = CardPart;
    SourceTable = "Dispatch List Line";
    Caption = 'Dispatch List';
    Editable = false;
    RefreshOnActivate = true;
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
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
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action("Start Operation")
            {
                ApplicationArea = All;
                Caption = 'Start Operation';
                Image = Start;
                ToolTip = 'Start working on the selected operation.';

                trigger OnAction()
                begin
                    StartOperation();
                end;
            }
            action("Complete Operation")
            {
                ApplicationArea = All;
                Caption = 'Complete Operation';
                Image = Complete;
                ToolTip = 'Mark the selected operation as complete.';
                Visible = false;

                trigger OnAction()
                begin
                    CompleteOperation();
                end;
            }
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;
                ToolTip = 'Refresh the dispatch list with current data.';

                trigger OnAction()
                begin
                    LoadDispatchList();
                end;
            }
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
        FiletManagment: Codeunit "ShopFloor User Filter Mngement";
    begin
        LoadDispatchList();
        if not ShopFloorEmployee.GetByUser(UserId()) then
            exit;
        FiletManagment.ApplyDispatchListFilter(rec, ShopFloorEmployee."No.");
    end;

    local procedure LoadDispatchList()
    var
        ProdOrderLine: Record "Prod. Order Line";
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        Item: Record Item;
        WorkCenter: Record "Work Center";
        ShopFloorEmployee: Record "Shop Floor Employee";
        ProductionOrderFilter: Text;
        WorkCenterFilter: Text;
        IsHandled: Boolean;
        Itemtracking: Record "Item Tracking Code";

    begin
        Rec.DeleteAll();

        if not ShopFloorEmployee.GetByUser(UserId()) then
            exit;


        if ProdOrderLine.FindSet() then
            repeat
                ProdOrderRoutingLine.SetRange(Status, ProdOrderLine.Status);
                ProdOrderRoutingLine.SetRange("Prod. Order No.", ProdOrderLine."Prod. Order No.");
                ProdOrderRoutingLine.SetRange("Routing Reference No.", ProdOrderLine."Line No.");

                if ProdOrderRoutingLine.FindSet() then
                    repeat

                        Rec.Init();
                        Rec."Production Order No." := ProdOrderRoutingLine."Prod. Order No.";
                        Rec."Line No." := ProdOrderRoutingLine."Routing Reference No.";
                        Rec."Item No." := ProdOrderLine."Item No.";

                        if Item.Get(ProdOrderLine."Item No.") then
                            Rec."Item Description" := Item.Description;

                        Rec."Routing No." := ProdOrderRoutingLine."Routing No.";
                        Rec."Operation No." := ProdOrderRoutingLine."Operation No.";
                        Rec."Operation Description" := ProdOrderRoutingLine.Description;
                        Rec."Work Center No." := ProdOrderRoutingLine."Work Center No.";
                        Rec.Status := ProdOrderRoutingLine."Routing Status";

                        if WorkCenter.Get(ProdOrderRoutingLine."Work Center No.") then
                            Rec."Work Center Name" := WorkCenter.Name;
                        Rec."Start Date" := ProdOrderRoutingLine."Starting Date";
                        Rec."Due Date" := ProdOrderRoutingLine."Ending Date";
                        rec."User ID" := UserId;
                        // Rec.Priority := ProdOrderRoutingLine.Priority;//recheck

                        OnBeforeDispatchLineInsert(Rec, ProdOrderRoutingLine, IsHandled);
                        if not IsHandled then
                            Rec.Insert();
                    until ProdOrderRoutingLine.Next() = 0;
            until ProdOrderLine.Next() = 0;
    end;

    local procedure StartOperation()
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ShopTimeSheet: Record "Shop Time Sheet";
        ShopTimeSheet1: Record "Shop Time Sheet";
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopTimeSHeetCard: page "Shop Time Sheet Card";
        Item: Record Item;
        QTManagment: Codeunit "Quality Test Management";
        Itemtracking: Record "Item Tracking Code";
        ShopSetup: Record "Shop Floor Setup";
    begin
        if not ShopFloorEmployee.GetByUser(UserId()) then
            Error('No shop floor employee record found for current user.');
        ShopTimeSheet.Init();
        ShopTimeSheet."Employee No." := ShopFloorEmployee."No.";
        ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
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
        ShopTimeSheet."Previous Operation No." := rec."Previous Operation No.";
        ShopTimeSheet."routing Link Code" := rec."Routing Link Code";
        if item.get(rec."Item No.") then begin
            if Itemtracking.get(Item."Item Tracking Code") then
                if Itemtracking."SN Manuf. Inbound Tracking" then
                    ShopTimeSheet."Output Quantity" := 0;//output quatitiy is now 0
        end;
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
        CurrPage.Update();
        ShopSetup.get;
        CreateShopComponent(rec."Production Order No.", Rec."Line No.", ShopTimeSheet."Entry No.");
        ShopTimeSHeetCard.SetRecord(ShopTimeSheet);
        ShopTimeSHeetCard.Run();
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

        ShopTimeSheet.SetRange("Employee No.", ShopFloorEmployee."Active Employee user");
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

    procedure CreateShopComponent(ProdOrderNo: Code[20]; ProdOrderLineNo: Integer; EntryNo: Integer)
    var
        ProdOrderComponent: Record "Prod. Order Component";
        ShopComponentTracking: Record "Shop Component Tracking";
        LineNo: Integer;
    begin
        ProdOrderComponent.SetRange("Prod. Order No.", ProdOrderNo);
        ProdOrderComponent.SetRange("Prod. Order Line No.", ProdOrderLineNo);
        ProdOrderComponent.SetRange(Status, ProdOrderComponent.Status::Released);
        ProdOrderComponent.Setfilter("Flushing Method", '%1|%2', ProdOrderComponent."Flushing Method"::Manual,ProdOrderComponent."Flushing Method"::"Pick + Manual");

        if ProdOrderComponent.FindSet() then begin
            repeat
                ShopComponentTracking.Init();
                ShopComponentTracking."Entry No." := EntryNo;
                ShopComponentTracking."Line No." := ProdOrderComponent."Line No.";
                ShopComponentTracking."Item No." := ProdOrderComponent."Item No.";
                ShopComponentTracking.Quantity := ProdOrderComponent."Qty. per Unit of Measure";

                if not ShopComponentTracking.Insert() then
                    ShopComponentTracking.Modify();

                LineNo += 10000; 
            until ProdOrderComponent.Next() = 0;
        end;
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeDispatchLineInsert(var DispatchListLine: Record "Dispatch List Line"; ProdOrderRoutingLine: Record "Prod. Order Routing Line"; var IsHandled: Boolean)
    begin
    end;

    var
        StatusStyle: Text;
}