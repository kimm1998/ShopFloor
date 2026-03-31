page 50123 "Shop Component Tracking List"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "Shop Component Tracking";
    Caption = 'Suivi des composants';
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the component item number.';
                }
                field("Serial No."; Rec."Serial No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the scanned serial number.';
                    Editable = SerialEditable;
                    trigger OnValidate()
                    begin
                        Rec.Modify(true);
                        CurrPage.Update(true);
                    end;
                }
                field("Lot No."; Rec."Lot No.")
                {
                    ApplicationArea = all;
                    Editable = lotEditable;
                    ToolTip = 'Specifies the scanned lot number.';
                    trigger OnValidate()
                    begin
                        Rec.Modify(true);
                        CurrPage.Update(true);
                    end;
                }
                field("Quantity"; Rec."Quantity")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the quantity consumed.';
                }
            }

        }
    }


    actions
    {
        area(Processing)
        {

        }
    }
    procedure CheckSerialOrLot();
    var
        Itemtracking: Record "Item Tracking Code";
        Item: Record Item;
    begin
        if item.get(rec."Item No.") then begin
            if Itemtracking.get(Item."Item Tracking Code") then
                if Itemtracking."SN Manuf. Inbound Tracking" then
                    SerialEditable := true
                else
                    SerialEditable := false;
            if Itemtracking."Lot Manuf. Inbound Tracking" then
                lotEditable := true
            else
                lotEditable := false;
        end;
    end;

    trigger OnAfterGetCurrRecord()
    var
        myInt: Integer;
    begin
        CheckSerialOrLot()
    end;

    procedure setSheetPage(ParentRec: Record "Shop Time Sheet")
    begin
        ParentTimeSheet := ParentRec;
    end;

    var
        SerialEditable: Boolean;
        lotEditable: Boolean;
        ParentTimeSheet: Record "Shop Time Sheet";

}