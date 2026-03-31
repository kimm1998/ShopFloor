page 50160 "Shop Assembly Wizard"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    UsageCategory = Tasks;
    SourceTable = "Shop Time Sheet";
    Caption = 'Shop Assembly Wizard';
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            group(ScanStep)
            {
                Caption = 'Scan Serial';
                Visible = false;

                field("Employee Name"; Rec."Employee Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Production Order No."; Rec."Production Order No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Operation No."; Rec."Operation No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Serial No."; Rec."Serial No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Scanned serial number.';
                }

                group(ScanActions)
                {
                    Caption = 'Actions';
                    field(ScanHint; ScanHintTxt)
                    {
                        ApplicationArea = All;
                        Editable = false;
                        ToolTip = 'Tap Scan to open camera/barcode reader. Keyboard not required.';
                    }
                }
            }

            group(ConsumptionStep)
            {
                Caption = 'Consumption';
                Visible = IsConsumption;
                field(InputText; InputValue)
                {
                    ApplicationArea = All;
                    Caption = 'Value';
                    ToolTip = 'Enter the value';
                    ShowMandatory = true;
                    trigger OnValidate()
                    var
                        myInt: Integer;
                    begin
                        ValidateComponentSN(InputValue);

                        InputValue := '';
                        CurrPage.SetFieldFocus.SetFocusOnField('InputText');
                        CurrPage.Update(true);
                        CurrPage.SetFieldFocus.refocusInput2('InputText');
                        CheckIfCompScanned;
                        CurrPage.Update();
                    end;
                }
                usercontrol(SetFieldFocus; SetFieldFocus)
                {
                    ApplicationArea = All;
                    trigger Ready()
                    begin
                        CurrPage.SetFieldFocus.SetFocusOnField('InputText');
                    end;
                }
                part(Components; "Shop Component Tracking List")
                {
                    ApplicationArea = All;
                    SubPageLink = "Entry No." = field("Entry No.");
                }
            }

            group(QualityStep)
            {
                Caption = 'Quality';
                Visible = IsQTy;

                field(QualityNote; QualityNoteTxt)
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Open the quality card to record results.';
                }
                part(TestLines; "Quality Test Results")
                {
                    ApplicationArea = All;
                    SubPageLink = "Entry No." = field("Entry No.");
                    Caption = 'Test Results';
                }
            }

            group(SummaryStep)
            {
                Caption = 'Summary';
                Visible = IsSummary;

                group(GeneralSummary)
                {
                    Caption = 'General';
                    field("Item No._Sum"; Rec."Item No.") { ApplicationArea = All; Editable = false; Caption = 'Item No.'; }
                    field("Serial No._Sum"; Rec."Serial No.") { ApplicationArea = All; Editable = false; Caption = 'Serial No.'; }
                    field("Output Quantity"; Rec."Output Quantity") { ApplicationArea = All; Editable = IsItemSerialEditable; }
                    field("Rejected Quantity"; Rec."Rejected Quantity") { ApplicationArea = All; }
                    field("Run Time"; Rec."Run Time") { ApplicationArea = All; Editable = false; }
                    field("Assembly Total Time"; Rec."Assembly Total Time") { ApplicationArea = All; Editable = false; Caption = 'Total Time'; }
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Back)
            {
                ApplicationArea = All;
                Caption = 'Back';
                Image = PreviousRecord;
                Promoted = true;
                PromotedCategory = Process;
                InFooterBar = true;
                Visible = not IsScan;

                trigger OnAction()
                begin
                    PrevStep;
                end;
            }

            action(Next)
            {
                ApplicationArea = All;
                Caption = 'Next';
                Image = NextRecord;
                Promoted = true;
                InFooterBar = true;
                PromotedCategory = Process;
                Visible = not IsSummary;

                trigger OnAction()
                begin
                    if ValidateStep(CurrStep) then
                        NextStep;
                end;
            }

            action(Finish)
            {
                ApplicationArea = All;
                Caption = 'Finish';
                Image = Post;
                Promoted = true;
                InFooterBar = true;
                PromotedCategory = Process;
                Visible = IsSummary;

                trigger OnAction()
                var
                    function: Codeunit "Shop Floor Functions";
                begin
                    if not ValidateStep(CurrStep::Summary) then
                        exit;
                    rec."Clock Out"();
                    CheckIfTestRequired1;
                    CheckIfLastOperationWithSerial;
                    PostTimeSheetOutput();
                    CheckLPRequirement;
                    CurrPage.Close();
                end;
            }
            action(DoScan)
            {
                ApplicationArea = All;
                Caption = 'Scan';
                Image = BarCode;
                Promoted = true;
                InFooterBar = true;
                PromotedCategory = Process;
                Visible = IsScan;

                trigger OnAction()
                begin
                    DoScanSerial();
                end;
            }

            action(ScanComponent)
            {
                ApplicationArea = All;
                Caption = 'Scan Component SN';
                Image = BarCode;
                Promoted = true;
                InFooterBar = true;
                PromotedCategory = Process;
                Visible = IsConsumption;

                trigger OnAction()
                var
                    SerialNo: Code[50];
                begin
                    SerialNo := EnterSerialNumber();
                    // SerialNo := EnterSerialNumber('Scan Component Serial', 'Scan or enter the component serial:');
                    if SerialNo = '' then
                        exit;
                    ApplyComponentSerialToMainAndNested(SerialNo);
                end;
            }

            action(ConsumeOne)
            {
                ApplicationArea = All;
                Caption = 'Consume 1';
                Image = NewLine;
                Promoted = true;
                InFooterBar = true;
                PromotedCategory = Process;
                Visible = IsConsumption;

                trigger OnAction()
                begin
                    ConsumeSelected(1);
                end;
            }

            action(ConsumeAll)
            {
                ApplicationArea = All;
                Caption = 'Consume All';
                Image = Complete;
                Promoted = true;
                InFooterBar = true;
                PromotedCategory = Process;
                Visible = IsConsumption;

                trigger OnAction()
                begin
                    ConsumeAllForEntry;
                end;
            }

            // ===== Step 3 Actions (Quality) =====
            action(OpenQualityCard)
            {
                ApplicationArea = All;
                Caption = 'Open Quality Card';
                Image = ListPage;
                Promoted = true;
                InFooterBar = true;
                PromotedCategory = Process;
                Visible = IsQTy;

                trigger OnAction()
                var
                    QualityTestCard: page "Quality Test Result Card";
                    QualityTestHeader: Record "Quality Test Result Header";
                begin
                    QualityTestHeader.Reset();
                    QualityTestHeader.SetRange("Entry No.", Rec."Entry No.");
                    QualityTestCard.SetTableView(QualityTestHeader);
                    QualityTestCard.RunModal();
                end;
            }

            // Launch from anywhere
            action(OpenFromCard)
            {
                ApplicationArea = All;
                Caption = 'Open Wizard';
                Image = Wizard;
                InFooterBar = true;
                Promoted = false;
                Visible = false; // will be Visible on the page extension entry point
            }
        }
    }

    trigger OnOpenPage()
    begin
        IsLastOperation := CheckIfLastOperation();
        IsPLRequired := CheckIfItemPLRequired();
        IsItemSerialEditable := CheckIfItemSerialEditable();

        // CurrStep := CurrStep::Scan;
        CurrStep := CurrStep::Consumption;

        if Rec."Serial No." = '' then
            DoScanSerial();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        IsLastOperation := CheckIfLastOperation();
        IsPLRequired := CheckIfItemPLRequired();
        IsItemSerialEditable := CheckIfItemSerialEditable();
        ValidateCurrStepVisibility;
    end;

    var
        CurrStep: Enum "ONT ShopAsm Wizard Step";
        InputValue: Text;
        IsScan: Boolean;
        IsQTy: Boolean;
        IsConsumption: Boolean;
        IsSummary: Boolean;
        ScanHintTxt: Label 'Tap Scan to capture the main Serial No. The camera/barcode reader will open.';
        QualityNoteTxt: Label 'Tap "Open Quality Card" to record results (required items must be completed before Finish).';

        IsLastOperation: Boolean;
        IsPLRequired: Boolean;
        IsItemSerialEditable: Boolean;

    // ---------------------------
    // Navigation helpers
    // ---------------------------
    local procedure NextStep()
    begin
        case CurrStep of
            CurrStep::Scan:
                CurrStep := CurrStep::Consumption;
            CurrStep::Consumption:
                CurrStep := CurrStep::Quality;
            CurrStep::Quality:
                CurrStep := CurrStep::Summary;
        end;
    end;

    local procedure PrevStep()
    begin
        case CurrStep of
            CurrStep::Consumption:
                CurrStep := CurrStep::Scan;
            CurrStep::Quality:
                CurrStep := CurrStep::Consumption;
            CurrStep::Summary:
                CurrStep := CurrStep::Quality;
        end;
    end;

    local procedure ValidateStep(S: Enum "ONT ShopAsm Wizard Step"): Boolean
    begin
        case S of
            S::Scan:
                begin
                    if not IsItemSerialEditable then
                        Rec.TestField("Serial No.");
                    exit(true);
                end;
            S::Consumption:
                exit(true);
            S::Quality:
                begin
                    if not QualityCompleteIfRequired() then begin
                        Message('Complete required quality tests before proceeding.');
                        exit(false);
                    end;
                    exit(true);
                end;
            S::Summary:
                exit(true);
        end;
    end;

    // ---------------------------
    // Step 1 - Scan
    // ---------------------------
    local procedure DoScanSerial()
    var
        SerialNo: Code[50];
        CurrRec: Record "Shop Time Sheet";
    begin
        SerialNo := EnterSerialNumber();
        // SerialNo := EnterSerialNumber('Scan Serial Number', 'Please scan or enter the main Serial Number:');
        if SerialNo = '' then
            exit;
        CurrRec.get(rec."Entry No.");
        CurrRec.Validate("Serial No.", SerialNo);
        CurrRec.Modify(false);
        ApplyMainSerialToComponents(SerialNo);
    end;

    // local procedure EnterSerialNumber(DialogTitle: Text; DialogDesc: Text): Code[50]
    // var
    //     InputDialog: Page "Input Dialog";
    // begin
    //     InputDialog.SetTitle(DialogTitle);
    //     InputDialog.SetDescription(DialogDesc);
    //     InputDialog.SetText('');
    //     Commit();
    //     if InputDialog.RunModal() = Action::OK then
    //         exit(InputDialog.GetText());
    //     exit('');
    // end;
    local procedure EnterSerialNumber(): Code[50]
    var
        InputDialog: Page "Input Dialog2";
        // InputDialog: Page "Input Dialog";
        SerialNo: Code[50];
    begin
        InputDialog.SetTitle('Scan Serial Number');
        InputDialog.SetDescription('Please scan or enter the component serial number:');
        InputDialog.SetText('');
        InputDialog.GetSerial(rec."Entry No.");

        if InputDialog.RunModal() = ACTION::OK then
            exit(InputDialog.GetText());

        exit('');
    end;

    local procedure ApplyMainSerialToComponents(SerialNo: Code[50])
    var
        Item: Record Item;
        ProductionBOMLine: Record "Production BOM Line";
        ProductionBOMLine1: Record "Production BOM Line";
        ShopComponentTracking: Record "Shop Component Tracking";
    begin
        Item.Reset();
        Item.SetRange("No.", Rec."Item No.");
        if Item.FindFirst() then begin
            // Direct main components
            ProductionBOMLine.Reset();
            ProductionBOMLine.SetRange("Production BOM No.", Item."Production BOM No.");
            ProductionBOMLine.SetRange("Main COmponent", true);
            if ProductionBOMLine.FindSet() then
                repeat
                    ShopComponentTracking.Reset();
                    ShopComponentTracking.SetRange("Entry No.", Rec."Entry No.");
                    ShopComponentTracking.SetRange("Item No.", ProductionBOMLine."No.");
                    if ShopComponentTracking.FindFirst() then begin
                        ShopComponentTracking.Validate("Serial No.", SerialNo);
                        ShopComponentTracking.Modify();
                    end;
                until ProductionBOMLine.Next() = 0;

            // Nested BOM main components
            ProductionBOMLine.Reset();
            ProductionBOMLine.SetRange("Production BOM No.", Item."Production BOM No.");
            ProductionBOMLine.SetRange(Type, ProductionBOMLine.Type::"Production BOM");
            if ProductionBOMLine.FindSet() then
                repeat
                    ProductionBOMLine1.Reset();
                    ProductionBOMLine1.SetRange("Production BOM No.", ProductionBOMLine."No.");
                    ProductionBOMLine1.SetRange("Main COmponent", true);
                    if ProductionBOMLine1.FindSet() then
                        repeat
                            ShopComponentTracking.Reset();
                            ShopComponentTracking.SetRange("Entry No.", Rec."Entry No.");
                            ShopComponentTracking.SetRange("Item No.", ProductionBOMLine1."No.");
                            if ShopComponentTracking.FindFirst() then begin
                                ShopComponentTracking.Validate("Serial No.", SerialNo);
                                ShopComponentTracking.Modify();
                            end;
                        until ProductionBOMLine1.Next() = 0;
                until ProductionBOMLine.Next() = 0;
        end;
    end;

    // ---------------------------
    // Step 2 - Consumption helpers
    // ---------------------------
    local procedure ConsumeSelected(Qty: Decimal)
    var
        Comp: Record "Shop Component Tracking";
        Functions: Codeunit "Shop Floor Functions";
    begin
        CurrPage.Components.PAGE.SetSelectionFilter(Comp);
        if Comp."Entry No." = 0 then begin
            Message('Select a component line first.');
            exit;
        end;

        Comp.Validate(Quantity, Qty);
        Comp.Modify();

        Functions.CreateConsumption(Comp, Rec."Production Order No.", Rec."Line No.");
        Functions.PostConsumptionJournal(Rec."Production Order No.");
    end;

    local procedure ConsumeAllForEntry()
    var
        Comp: Record "Shop Component Tracking";
        Functions: Codeunit "Shop Floor Functions";
    begin
        Comp.Reset();
        Comp.SetRange("Entry No.", Rec."Entry No.");
        if Comp.FindSet() then
            repeat
                Functions.CreateConsumption(Comp, Rec."Production Order No.", Rec."Line No.");
                Functions.PostConsumptionJournal(Rec."Production Order No.");
            until Comp.Next() = 0;

        Message('All component lines were posted as consumption.');
    end;

    local procedure ApplyComponentSerialToMainAndNested(SerialNo: Code[50])
    begin
        ApplyMainSerialToComponents(SerialNo);
    end;

    local procedure QualityCompleteIfRequired(): Boolean
    var
        Header: Record "Quality Test Result Header";
        Line: Record "Quality Test Result";
    begin
        Header.Reset();
        Header.SetRange("Entry No.", Rec."Entry No.");
        Header.SetRange("Test required", true);
        if not Header.FindFirst() then
            exit(true); // not required

        Line.Reset();
        Line.SetRange("Entry No.", Header."Entry No.");
        if Line.FindSet() then
            repeat
                if Line."Pass/Fail Result" = Line."Pass/Fail Result"::" " then
                    exit(false);
            until Line.Next() = 0;

        exit(true);
    end;

    local procedure PostTimeSheetOutput()
    var
        ItemJournalLine: Record "Item Journal Line";
        Functions: Codeunit "Shop Floor Functions";
        ProdOrder: Record "Production Order";
        WorkCenter: Record "Work Center";
        ShopComponentsTracking: Record "Shop Component Tracking";
    begin
        WorkCenter.Reset();
        WorkCenter.SetRange("No.", Rec."Work Center No.");
        if WorkCenter.FindFirst() then;

        if ProdOrder.Get(ProdOrder.Status::Released, Rec."Production Order No.") then;

        // Ensure pending component lines are posted
        ShopComponentsTracking.Reset();
        ShopComponentsTracking.SetRange("Entry No.", Rec."Entry No.");
        if ShopComponentsTracking.FindSet() then
            repeat
                Functions.CreateConsumption(ShopComponentsTracking, Rec."Production Order No.", Rec."Line No.");
                Functions.PostConsumptionJournal(Rec."Production Order No.");
            until ShopComponentsTracking.Next() = 0;

        if not Rec."Is Activity" then begin
            Functions.InitOutputJournal(ItemJournalLine);
            // Functions.GenerateOutputJournal(ItemJournalLine, ProdOrder, Rec, CheckIfLastOperation, true, WorkCenter."Assembly Work Center");//Remove the assembly workcenter process
            Functions.GenerateOutputJournal(ItemJournalLine, ProdOrder, Rec, CheckIfLastOperation, true, true);
            Functions.PostOutputJournal(Rec."Production Order No.");
            Functions.FinishRouting(Rec);
        end;

        Rec.Status := Rec.Status::Finished;
        Rec."End Time" := CurrentDateTime;
        Rec."Posting Date" := Today;
        Rec.Modify();
    end;

    local procedure CheckIfLastOperation(): Boolean
    var
        ProOrderRoutingLine: Record "Prod. Order Routing Line";
    begin
        ProOrderRoutingLine.Reset();
        ProOrderRoutingLine.SetRange("Routing No.", Rec."Routing No.");
        ProOrderRoutingLine.SetRange("Routing Reference No.", Rec."Line No.");
        ProOrderRoutingLine.SetRange(Status, ProOrderRoutingLine.Status::Released);
        ProOrderRoutingLine.SetRange("Prod. Order No.", Rec."Production Order No.");
        if ProOrderRoutingLine.FindLast() then
            exit(ProOrderRoutingLine."Operation No." = Rec."Operation No.");
        exit(false);
    end;

    local procedure CheckIfLastOperationWithSerial()
    var
        ProOrderRoutingLine: Record "Prod. Order Routing Line";
    begin
        ProOrderRoutingLine.Reset();
        ProOrderRoutingLine.SetRange("Routing No.", Rec."Routing No.");
        ProOrderRoutingLine.SetRange("Routing Reference No.", Rec."Line No.");
        ProOrderRoutingLine.SetRange(Status, ProOrderRoutingLine.Status::Released);
        ProOrderRoutingLine.SetRange("Prod. Order No.", Rec."Production Order No.");
        if ProOrderRoutingLine.FindLast() then
            if ProOrderRoutingLine."Operation No." = Rec."Operation No." then
                CheckIfSerialMandatory;
    end;

    local procedure CheckIfSerialMandatory()
    var
        ItemTracking: Record "Item Tracking Code";
        ItemRec: Record Item;
    begin
        if ItemRec.Get(Rec."Item No.") then
            if ItemTracking.Get(ItemRec."Item Tracking Code") then
                if ItemTracking."SN Manuf. Inbound Tracking" then
                    Rec.TestField("Serial No.");
    end;

    local procedure CheckIfItemSerialEditable(): Boolean
    var
        ItemTracking: Record "Item Tracking Code";
        ItemRec: Record Item;
    begin
        if ItemRec.Get(Rec."Item No.") then
            if ItemTracking.Get(ItemRec."Item Tracking Code") then
                if ItemTracking."SN Manuf. Inbound Tracking" then
                    exit(false) // When SN is mandatory, lock Output Quantity
                else
                    exit(true);
        exit(true);
    end;

    local procedure CheckIfItemPLRequired(): Boolean
    var
        ItemRec: Record Item;
    begin
        if ItemRec.Get(Rec."Item No.") then
            exit(ItemRec."Output to License Plate");
        exit(false);
    end;

    local procedure CheckLPRequirement(): Boolean
    var
        ItemRec: Record Item;
    begin
        if CheckIfLastOperation then
            if ItemRec.Get(Rec."Item No.") then
                if ItemRec."Output to License Plate" then
                    CreateLicensePlateLineForItem2;
    end;

    local procedure CreateLicensePlateLineForItem2()
    var
        LPHeader: Record "IWX LP Header";
        LPLine: Record "IWX LP Line";
        LPLine1: Record "IWX LP Line";
    begin
        LPHeader.SetRange("Item No.", Rec."Item No.");
        LPHeader.SetRange("ONT Source No", Rec."Production Order No.");
        LPHeader.SetRange(Active, true);
        if LPHeader.FindFirst() then begin
            LPLine1.Reset();
            LPLine1.SetRange("License Plate No.", LPHeader."No.");
            LPLine1.SetRange("Serial No.", Rec."Serial No.");
            if LPLine1.FindFirst() then begin
                if LPLine1.Quantity = Rec."Output Quantity" then
                    exit
                else begin
                    LPLine1.Quantity := Rec."Output Quantity";
                    LPLine1.Modify();
                end;
            end else begin
                LPLine.Init();
                LPLine."License Plate No." := LPHeader."No.";
                LPLine."Line No." := GetNextLPLineNo(LPHeader."No.");
                LPLine.Type := LPLine.Type::Item;
                LPLine."No." := Rec."Item No.";
                LPLine.Description := Rec."Item Description";
                LPLine."Source No" := LPHeader."ONT Source No";
                if Rec."Serial No." <> '' then
                    LPLine.Quantity := 1
                else
                    LPLine.Quantity := Rec."Output Quantity";
                LPLine."Serial No." := Rec."Serial No.";
                LPLine.Insert();
                LPLine.Quantity := 1;
                Rec.Modify();
            end;
            Message('License Plate Line created for Item %1 under License Plate %2.', Rec."Item No.", LPHeader."No.");
        end else
            Error('There is no active License Plate for the Item. Please create one.');
    end;

    local procedure GetNextLPLineNo(LPNo: Code[20]): Integer
    var
        LPLine: Record "IWX LP Line";
    begin
        LPLine.SetRange("License Plate No.", LPNo);
        if LPLine.FindLast() then
            exit(LPLine."Line No." + 10000)
        else
            exit(10000);
    end;

    // ---------------------------
    // Quality re-check (equivalent to CheckIfTestRequired1)
    // ---------------------------
    local procedure CheckIfTestRequired1()
    var
        QualityHeader: Record "Quality Test Result Header";
        QualityLine: Record "Quality Test Result";
    begin
        QualityHeader.Reset();
        QualityHeader.SetRange("Entry No.", Rec."Entry No.");
        QualityHeader.SetRange("Test required", true);
        if QualityHeader.FindFirst() then begin
            QualityLine.SetRange("Entry No.", QualityHeader."Entry No.");
            if QualityLine.FindSet() then
                repeat
                    if QualityLine."Pass/Fail Result" = QualityLine."Pass/Fail Result"::" " then
                        Error('This item did not run the required test.');
                until QualityLine.Next() = 0;
        end;
    end;

    local procedure ValidateCurrStepVisibility()
    begin
        begin
            IsConsumption := false;
            IsQTy := false;
            IsScan := false;
            IsSummary := false;
            case CurrStep of
                CurrStep::Scan:
                    IsScan := true;
                CurrStep::Consumption:
                    begin
                        IsConsumption := true;
                        CurrPage.SetFieldFocus.SetFocusOnField('InputText');
                    end;
                CurrStep::Quality:
                    IsQTy := true;
                CurrStep::Summary:
                    IsSummary := true;
            end;
        end;
    end;

    // procedure ValidateComponentSN(SerialNo: code[50])
    // var
    //     ItemLedEntry: Record "Item Ledger Entry";
    //     ShopComponentTracking: Record "Shop Component Tracking";
    // begin
    //     ItemLedEntry.Reset();
    //     ItemLedEntry.SetRange("Serial No.", SerialNo);
    //     if ItemLedEntry.FindFirst() then begin
    //         ShopComponentTracking.SetRange("Item No.", ItemLedEntry."Item No.");
    //         ShopComponentTracking.SetFIlter("Serial No.", '');
    //         if ShopComponentTracking.FindFirst() then begin
    //             ShopComponentTracking.Validate("Serial No.", SerialNo);
    //             ShopComponentTracking.Modify();
    //         end;

    //     end
    //     else
    //         Error('The Serial No. %1 does not match any of your Componenets', rec."Item No.", rec."Serial No.");
    // end;
    procedure CheckIfCompScanned()
    var
        ShopComponentTracking: Record "Shop Component Tracking";
    begin
        ShopComponentTracking.SetRange("Entry No.", rec."Entry No.");
        ShopComponentTracking.SetRange("Serial No.", '');
        if ShopComponentTracking.FindFirst() then
            exit
        else
            NextStep;
    end;


    procedure ValidateComponentSN(SerialNo: code[50])
    var
        ItemLedEntry: Record "Item Ledger Entry";
        ShopComponentTracking: Record "Shop Component Tracking";
    begin
        ItemLedEntry.Reset();
        ItemLedEntry.SetRange("Serial No.", SerialNo);
        if ItemLedEntry.FindFirst() then begin
            repeat
                ShopComponentTracking.SetRange("Item No.", ItemLedEntry."Item No.");
                ShopComponentTracking.SetRange("Entry No.", rec."Entry No.");
                ShopComponentTracking.SetFIlter("Serial No.", '');
                if ShopComponentTracking.FindFirst() then begin
                    ShopComponentTracking.Validate("Serial No.", SerialNo);
                    ShopComponentTracking.Modify();
                end;
            until ItemLedEntry.Next() = 0;
        end
        else
            Error('The Serial No. %1 does not match any of your Componenets', rec."Item No.", rec."Serial No.");
    end;
}
