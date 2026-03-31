codeunit 50129 "ONT Finsh Production Order Mgt"
{

    trigger OnRun()
    begin
        AutoFinishProdOrder;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Prod. Order Status Management", OnBeforeChangeStatusOnProdOrder, '', false, false)]
    local procedure "Prod. Order Status Management_OnBeforeChangeStatusOnProdOrder"(var ProductionOrder: Record "Production Order"; NewStatus: Option; var IsHandled: Boolean; NewPostingDate: Date; NewUpdateUnitCost: Boolean)
    var
        ProductionorderStatus: Option Quote,Planned,"Firm Planned",Released,Finished; //!!
    begin
        if NewStatus = ProductionorderStatus::Finished then
            CheckIfCanFinishProdOrder(ProductionOrder);
    end;


    local procedure CheckIfCanFinishProdOrder(var ProductionOrder: Record "Production Order")
    begin
        ProductionOrder.CalcFields("ONT Remaining Consumption", "ONT Remaining Output", "ONT Pending Time Cards");

        if ProductionOrder."ONT Remaining Consumption" <> 0 then
            Error('Cannot finish production order. There is remaining consumption.');

        if ProductionOrder."ONT Remaining Output" <> 0 then
            Error('Cannot finish production order. There is remaining output.');

        if ProductionOrder."ONT Pending Time Cards" <> 0 then
            Error('Cannot finish production order. There are pending time cards.');

        if PendingOperationExisting(ProductionOrder."No.", ProductionOrder.Status) then
            Error('Cannot finish production order. There are pending operations.');

        if OutstandingSubcontractorOrderExists(ProductionOrder."No.") then
            Error('Cannot finish production order. There are outstanding subcontractor orders.');


    end;




    procedure CanFinishProdOrder(var ProductionOrder: Record "Production Order"): Boolean
    begin
        ProductionOrder.CalcFields("ONT Remaining Consumption", "ONT Remaining Output", "ONT Pending Time Cards");
        if (ProductionOrder."ONT Remaining Consumption" = 0) and (ProductionOrder."ONT Remaining Output" = 0) and (ProductionOrder."ONT Pending Time Cards" = 0) then
            if not PendingOperationExisting(ProductionOrder."No.", ProductionOrder.Status) then
                if not OutstandingSubcontractorOrderExists(ProductionOrder."No.") then
                    exit(true);
    end;

    procedure AutoFinishProdOrder()
    var
        ProductionOrder: Record "Production Order";
        ProdOrderStatusManag: Codeunit "Prod. Order Status Management";
        NewStatus: Enum "Production Order Status";
    begin
        ProductionOrder.SetRange(Status, ProductionOrder.Status::Released);
        if ProductionOrder.FindFirst() then
            repeat
                if CanFinishProdOrder(ProductionOrder) then begin
                    ProdOrderStatusManag.ChangeProdOrderStatus(ProductionOrder, NewStatus::Finished, today, false);
                    COMMIT;
                end;
            until ProductionOrder.Next() = 0;
    end;

    procedure OutstandingSubcontractorOrderExists(ProdOrderNo: Code[20]): Boolean
    var
        PurchLine: Record "Purchase Line";
    begin
        PurchLine.SetCurrentKey("Document Type", Type, "Prod. Order No.", "Prod. Order Line No.", "Routing No.", "Operation No.");
        PurchLine.SetRange("Document Type", PurchLine."Document Type"::Order);
        PurchLine.SetRange(Type, PurchLine.Type::Item);
        PurchLine.SetRange("Prod. Order No.", ProdOrderNo);
        PurchLine.SetFilter("Outstanding Quantity", '<>%1', 0);
        if PurchLine.FindFirst then exit(true);
    end;

    procedure IsFinishedProdOrder(ProdOrderNo: Code[20]): Boolean
    var
        ProdOrder: Record "Production Order";
    begin
        exit(ProdOrder.get(ProdOrder.Status::Finished, ProdOrderNo));
    end;

    Procedure PendingOperationExisting(ProductionOrderNo: Code[20]; Status: enum "Production Order Status"): Boolean
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
    Begin
        ProdOrderRoutingLine.SetRange(Status, Status);
        ProdOrderRoutingLine.SetRange("Prod. Order No.", ProductionOrderNo);
        if ProdOrderRoutingLine.FindFirst() then
            repeat
                ProdOrderRoutingLine.CalcFields("ONT Output Quantity");
                if ProdOrderRoutingLine."ONT Output Quantity" = 0 then exit(true) until ProdOrderRoutingLine.next = 0;
    End;

    var

        ChnageStatusError: Label '';
}


