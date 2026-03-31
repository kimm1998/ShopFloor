codeunit 50131 "ONT Shopfloor Dispatch Loader"
{

    procedure Load(var Buf: Record "ONT Shopfloor Dispatch Buf" temporary; ProdOrderNoFilter: Text; WorkCenterFilter: Text; MachineCenterFilter: Text)
    var
        POLine: Record "Prod. Order Line";
        PRouting: Record "Prod. Order Routing Line";
    begin
        Buf.Reset();
        Buf.DeleteAll();

        POLine.Reset();
        POLine.SetRange(Status, POLine.Status::Released);
        if ProdOrderNoFilter <> '' then
            POLine.SetFilter("Prod. Order No.", ProdOrderNoFilter);

        if POLine.FindSet() then
            repeat
                PRouting.Reset();
                PRouting.SetRange(Status, PRouting.Status::Released);
                PRouting.SetRange("Prod. Order No.", POLine."Prod. Order No.");
                PRouting.SetRange("Routing Reference No.", POLine."Routing Reference No.");

                if WorkCenterFilter <> '' then
                    PRouting.SetFilter("Work Center No.", WorkCenterFilter);

                if PRouting.FindSet() then
                    repeat
                        Buf.Init();
                        Buf."Prod. Order No." := POLine."Prod. Order No.";
                        Buf."Prod. Order Line No." := POLine."Line No.";
                        Buf."Item No." := POLine."Item No.";
                        Buf."Item Description" := POLine.Description;
                        Buf."Routing Ref. No." := POLine."Routing Reference No.";
                        Buf."Operation No." := PRouting."Operation No.";
                        Buf."Operation Description" := PRouting.Description;
                        Buf."Work Center No." := PRouting."Work Center No.";
                        Buf."Quantity (Base)" := POLine."Quantity (Base)";
                        Buf."Remaining Qty. (Base)" := POLine."Remaining Qty. (Base)";
                        Buf.Status := Buf.Status::Released;
                        Buf."Due Date" := POLine."Due Date";
                        Buf."Starting Date-Time" := PRouting."Starting Date-Time";
                        Buf."Ending Date-Time" := PRouting."Ending Date-Time";
                        Buf."Work/Machine Caption" := 'Work ' + PRouting."Work Center No.";

                        Buf.Insert();
                    until PRouting.Next() = 0;

            until POLine.Next() = 0;
    end;

    procedure Load(var Buf: Record "Dispatch List Line" temporary)
    var
        POLine: Record "Prod. Order Line";
        WorkCenter: Record "Work Center";
        ShopEmployeeNo: code[20];
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        PRouting: Record "Prod. Order Routing Line";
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
        Buf.Reset();
        Buf.DeleteAll();

        POLine.Reset();
        POLine.SetRange(Status, POLine.Status::Released);


        if POLine.FindSet() then
            repeat
                PRouting.Reset();
                PRouting.SetRange(Status, PRouting.Status::Released);
                PRouting.SetRange("Prod. Order No.", POLine."Prod. Order No.");
                PRouting.SetRange("Routing Reference No.", POLine."Routing Reference No.");

                if PRouting.FindSet() then
                    repeat
                        Buf.Init();
                        Buf."Production Order No." := POLine."Prod. Order No.";
                        Buf."Item No." := POLine."Item No.";
                        Buf."Item Description" := POLine.Description;
                        Buf."Line No." := POLine."Line No.";
                        Buf."Operation No." := PRouting."Operation No.";
                        Buf."Operation Description" := PRouting.Description;
                        Buf."Work Center No." := PRouting."Work Center No.";
                        Buf.Quantity := POLine."Quantity (Base)";
                        Buf."Remaining Quantity" := POLine."Remaining Qty. (Base)";
                        Buf."Due Date" := POLine."Due Date";
                        Buf."Starting Date-Time" := PRouting."Starting Date-Time";
                        Buf."Ending Date-Time" := PRouting."Ending Date-Time";
                        buf.Status := PRouting.Status;
                        Buf."Routing No." := PRouting."Routing No.";
                        buf."User ID" := UserId;
                        Buf."Start Date" := PRouting."Starting Date";
                        Buf."Due Date" := PRouting."Ending Date";
                        Buf."Time Sheet Entry No." := PRouting."Time Sheet Entry No.";
                        buf."Previous Operation No." := PRouting."Previous Operation No.";
                        buf."Setup UOM" := PRouting."Setup Time Unit of Meas. Code";
                        Buf."Routing Link Code" := PRouting."Routing Link Code";
                        Buf."Employee no." := ShopEmployeeNo;
                        if WorkCenter.Get(PRouting."Work Center No.") then
                            buf."Work Center Name" := WorkCenter.Name;
                        Buf."Work Center No." := PRouting."Work Center No.";

                        Buf.Insert();
                        Buf.CalcFields("Production Order Quantity", "Received Quantity", "Finished Quantity");
                        if CheckIfNotFirstOperationItemScan(Buf) then begin

                            if buf."Finished Quantity" >= Buf."Production Order Quantity" then
                                Buf.Hide := true;
                        end
                        else
                            Buf.Hide := false;
                        buf.Modify()
                    until PRouting.Next() = 0;

            until POLine.Next() = 0;
    end;

    local procedure CheckIfNotFirstOperationItemScan(Rec: Record "Dispatch List Line"): Boolean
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
}
