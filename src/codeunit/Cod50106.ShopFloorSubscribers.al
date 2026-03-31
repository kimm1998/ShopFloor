codeunit 50106 "ShopFloor Sbscribers"
{
    trigger OnRun()
    begin


    end;

    [EventSubscriber(ObjectType::Table, Database::"Item Journal Batch", 'OnBeforeValidateItemTrackingOnLines', '', false, false)]
    local procedure OnBeforeValidateItemTrackingOnLines(var ItemJournalBatch: Record "Item Journal Batch"; var IsHandled: Boolean)
    var
        ItemJnlTemplate: Record "Item Journal Template";

    begin
        ItemJnlTemplate.Get(ItemJournalBatch."Journal Template Name");
        if (ItemJnlTemplate.Type = ItemJnlTemplate.Type::Output) or (ItemJnlTemplate.Type = ItemJnlTemplate.Type::Consumption) then
            IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Shop Time Sheet", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnAfterInsertEventShopTimeSheet(var Rec: Record "Shop Time Sheet")
    var
        ShopTimeSheet: Record "Shop Time Sheet";
        shopSetup: Record "Shop Floor Setup";
    begin
        shopSetup.get;
        if shopSetup."Restrict Emplye To 1 Timesheet" then begin
            ShopTimeSheet.Reset();
            // ShopTimeSheet.SetRange("Is Activity", false);
            // ShopTimeSheet.SetRange("Is Setup", false);
            ShopTimeSheet.SetRange("Employee No.", rec."Employee No.");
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
        end
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post", 'OnBeforeCode', '', false, false)]
    local procedure SkipConfirmForItemJournal(var ItemJournalLine: Record "Item Journal Line"; var HideDialog: Boolean)
    begin
        if (ItemJournalLine."Journal Batch Name" = 'SHOP FLOOR') then
            HideDialog := true;
    end;


    // [EventSubscriber(ObjectType::Table, Database::"Item Journal Line", 'OnAfterOutputValuePosting', '', false, false)]
    // local procedure OnAfterOutputValuePosting(var Result: Boolean; var ItemJournalLine: Record "Item Journal Line")
    // begin
    //     Result := ItemJournalLine."ONT LP Result";
    //     ItemJournalLine."ONT LP Result" := false;
    // end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Post Line", 'OnBeforeInsertCapLedgEntry', '', false, false)]
    local procedure InsertAdditionalCapLedgEntryFields(var CapLedgEntry: Record "Capacity Ledger Entry"; ItemJournalLine: Record "Item Journal Line")
    begin
        CapLedgEntry."Shop Employee No" := ItemJournalLine."Shop Employee No";
        CapLedgEntry.SerialNo := ItemJournalLine.SerialNo;
        CapLedgEntry."Time Sheet No" := ItemJournalLine."Time Sheet No";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Shop Time Sheet", 'OnAfterValidateEvent', 'Serial No.', false, false)]
    Local Procedure ScannedMainComponent(var Rec: Record "Shop Time Sheet")
    var
        Item: Record Item;
        ProductionBOMLine: Record "Production BOM Line";
        ProductionBOMLine1: Record "Production BOM Line";
        ShopComponentTracking: Record "Shop Component Tracking";
        ShopComponentTracking1: Record "Shop Component Tracking";
    begin
        Item.reset;
        Item.SetRange("No.", rec."Item No.");
        IF item.FindFirst() then begin
            ProductionBOMLine.Reset();
            ProductionBOMLine.SetRange("Production BOM No.", Item."Production BOM No.");
            ProductionBOMLine.SetRange("Main COmponent", true);
            if ProductionBOMLine.FindFirst() then begin
                repeat
                    ShopComponentTracking.Reset();
                    ShopComponentTracking.SetRange("Entry No.", Rec."Entry No.");
                    ShopComponentTracking.SetRange("Item No.", ProductionBOMLine."No.");
                    if ShopComponentTracking.FindFirst() then begin
                        ShopComponentTracking."Serial No." := Rec."Serial No.";
                        ShopComponentTracking.ScannedComponent(true);
                    end;
                    ShopComponentTracking1.Reset();
                    if ShopComponentTracking1.get(ShopComponentTracking."Entry No.", ShopComponentTracking."Line No.") then
                        ShopComponentTracking1.Modify(false);
                until ProductionBOMLine.next = 0;
            end;
            ProductionBOMLine.Reset();
            ProductionBOMLine.SetRange("Production BOM No.", Item."Production BOM No.");
            ProductionBOMLine.SetRange(Type, ProductionBOMLine.Type::"Production BOM");
            if ProductionBOMLine.FindSet() then begin
                repeat
                    ProductionBOMLine1.Reset();
                    ProductionBOMLine1.SetRange("Production BOM No.", ProductionBOMLine."No.");
                    ProductionBOMLine1.SetRange("Main COmponent", true);
                    if ProductionBOMLine1.FindFirst() then begin
                        repeat
                            ShopComponentTracking.Reset();
                            ShopComponentTracking.SetRange("Entry No.", Rec."Entry No.");
                            ShopComponentTracking.SetRange("Item No.", ProductionBOMLine1."No.");
                            if ShopComponentTracking.FindFirst() then begin
                                ShopComponentTracking."Serial No." := Rec."Serial No.";
                                ShopComponentTracking.ScannedComponent(true);
                                ShopComponentTracking1.Reset();
                                if ShopComponentTracking1.get(ShopComponentTracking."Entry No.", ShopComponentTracking."Line No.") then
                                    ShopComponentTracking1.Modify(false);
                            end
                        until ProductionBOMLine1.next = 0;
                    end;
                until ProductionBOMLine.next = 0;
            end;

        end;

    end;

    var
        myInt: Integer;
}