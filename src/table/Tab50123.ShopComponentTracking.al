table 50123 "Shop Component Tracking"
{
    DataClassification = CustomerContent;
    Caption = 'Shop Component Tracking';

    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Entry No.';
            TableRelation = "Shop Time Sheet";
        }
        field(2; "Line No."; Integer)
        {
            DataClassification = CustomerContent;
            Caption = 'Line No.';
        }
        field(3; "Item No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Item No.';
            TableRelation = Item;
        }
        field(4; "Serial No."; Code[50])
        {
            DataClassification = CustomerContent;
            Caption = 'Serial No.';
            trigger OnValidate()
            var
                myInt: Integer;
            begin
                NoSeriesExists(Rec."Serial No.");
                ScannedComponent(false);
                ValidateNoSeries();
            end;
        }
        field(5; "Quantity"; Decimal)
        {
            DataClassification = CustomerContent;
            Caption = 'Quantity';
            MinValue = 0;
        }
        field(6; "Scanned DateTime"; DateTime)
        {
            DataClassification = CustomerContent;
            Caption = 'Scanned DateTime';
            Editable = false;
        }
        field(7; "Operation No."; Code[20])
        { }
        field(8; "Bin Code"; Code[20])
        {

        }
        field(9; "Lot No."; Code[20])
        {
        }
        field(10; "Item Description"; Text[100])
        {
            Caption = 'Item Description';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Lookup(Item.Description where("No." = field("Item No.")));

        }
        field(11; "Is Repaired"; Boolean)
        {
            Caption = 'Is Repaired';
        }
    }

    keys
    {
        key(PK; "Entry No.", "Line No.")
        {
            Clustered = true;
        }
        key(SerialNo; "Serial No.")
        {
        }
    }

    procedure ValidateComponentSN(SerialNo: code[50])
    var
        ItemLedEntry: Record "Item Ledger Entry";
        ShopComponentTracking: Record "Shop Component Tracking";
    begin
        ItemLedEntry.Reset();
        ItemLedEntry.SetRange("Serial No.", SerialNo);
        if ItemLedEntry.FindFirst() then begin
            ShopComponentTracking.SetRange("Item No.", ItemLedEntry."Item No.");
            ShopComponentTracking.SetFIlter("Serial No.", '');
            if ShopComponentTracking.FindFirst() then begin
                ShopComponentTracking.Validate("Serial No.", SerialNo);
                ShopComponentTracking.Modify();
            end;

        end
        else
            Error('The Serial No. %1 does not match any of your Componenets', rec."Item No.", rec."Serial No.");
    end;

    procedure CheckifSerialMandatory(): Boolean
    var
        Itemtracking: Record "Item Tracking Code";
        Item: Record Item;
    begin
        if item.get(rec."Item No.") then begin
            if Itemtracking.get(Item."Item Tracking Code") then
                exit(Itemtracking."SN Info. Inbound Must Exist");
        end;
    end;

    procedure ScannedComponent(ScannedHeader: Boolean)
    var
        myInt: Integer;
        CapLedEntry: Record "Capacity Ledger Entry";
        ItemLedEntry: Record "Item Ledger Entry";
        ShopTimeSheet: Record "Shop Time Sheet";
        ShopTimeSheet1: Record "Shop Time Sheet";
        ShopTimeSheet2: Record "Shop Time Sheet";
    begin
        if CheckifSerialMandatory then begin
            if rec."Serial No." <> '' then begin
                ItemLedEntry.Reset();
                ItemLedEntry.SetRange("Item No.", rec."Item No.");
                ItemLedEntry.SetRange("Serial No.", rec."Serial No.");
                if ItemLedEntry.FindFirst() then begin
                    ShopTimeSheet.Reset();
                    ShopTimeSheet.SetRange("Entry No.", rec."Entry No.");
                    if ShopTimeSheet.FindFirst() then begin
                        if ScannedHeader then
                            ShopTimeSheet."Serial No." := rec."Serial No."
                        else
                            ShopTimeSheet."Serial No." := rec."Serial No.";
                        if ShopTimeSheet1.Get(ShopTimeSheet."Entry No.") then
                            ShopTimeSheet1.Modify(false);
                    end;
                    if not ScannedHeader then begin
                        if ShopTimeSheet1.Get(ShopTimeSheet."Entry No.") then
                            ShopTimeSheet1.Validate("Serial No.");
                    end;

                end
                else
                    Error('There is no Item No. %1 with Serial No. %2', rec."Item No.", rec."Serial No.");

            end
            else begin
                ShopTimeSheet.Reset();
                ShopTimeSheet.SetRange("Entry No.", rec."Entry No.");
                if ShopTimeSheet.FindFirst() then begin
                    if ScannedHeader then
                        ShopTimeSheet."Serial No." := ''
                    else
                        ShopTimeSheet.Validate("Serial No.", '');
                    if ShopTimeSheet2.get(ShopTimeSheet."Entry No.") then
                        ShopTimeSheet2.Modify();
                end;
            end;
        end;
    end;

    procedure ValidateNoSeries()
    var
        Item: Record Item;
        NoSeriesLine: Record "No. Series Line";
        NoSeriesMgt: Codeunit "No. Series";
        IsValid: Boolean;
    begin
        if Item.Get(rec."Item No.") then begin
            if Item."Serial Nos." = '' then
                exit;
            IsValid := false;
            NoSeriesLine.Reset();
            NoSeriesLine.SetRange("Series Code", Item."Serial Nos.");
            if NoSeriesLine.FindLast() then begin
                if ("Serial No." >= NoSeriesLine."Starting No.") and
                   ("Serial No." <= NoSeriesLine."Ending No.") then begin
                    IsValid := true;
                end;
            end;

            if not IsValid then
                Error('Serial Number %1 is not valid for the series %2 of Item %3',
                      "Serial No.", Item."Serial Nos.", Item."No.");
        end;
    end;

    procedure NoSeriesExists(SerialNo: Code[50]): Boolean
    var
        shopcomponenttracking: Record "Shop Component Tracking";
        ErrorLbl: Label 'Serial No. %1 already exist for Entry No. %2';
    begin
        shopcomponenttracking.SetRange("Serial No.", SerialNo);
        shopcomponenttracking.SetRange("Item No.", rec."Item No.");
        shopcomponenttracking.SetFilter("Entry No.", '<>%1', "Entry No.");
        shopcomponenttracking.SetRange("Is Repaired", false);
        if shopcomponenttracking.FindFirst() then
            Error(ErrorLbl, "Serial No.", shopcomponenttracking."Entry No.");

    end;

}