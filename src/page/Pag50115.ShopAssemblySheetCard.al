// page 50115 "Shop Assembly Sheet Card"//to remove
// {
//     PageType = Card;
//     ApplicationArea = All;
//     UsageCategory = None;
//     SourceTable = "Shop Time Sheet";
//     Caption = 'Feuille de Temps';
//     RefreshOnActivate = true;


//     layout
//     {
//         area(Content)
//         {
//             group(General)
//             {
//                 Caption = 'General';
//                 field("Entry No."; Rec."Entry No.")
//                 {
//                     ApplicationArea = All;
//                     Importance = Promoted;
//                     ToolTip = 'Specifies the time sheet entry number.';
//                     Editable = false;
//                     Visible = false;
//                 }
//                 field("Employee Name"; Rec."Employee Name")
//                 {
//                     ApplicationArea = All;
//                     Importance = Promoted;
//                     ToolTip = 'Specifies the employee Name.';
//                     Editable = false;
//                 }
//                 field("Production Order No."; Rec."Production Order No.")
//                 {
//                     Importance = Promoted;
//                     ApplicationArea = All;
//                     ToolTip = 'Specifies the production order number.';
//                     Editable = false;
//                 }
//                 field("Operation No."; Rec."Operation No.")
//                 {
//                     Importance = Promoted;
//                     ApplicationArea = All;
//                     ToolTip = 'Specifies the operation number.';
//                     Editable = false;
//                 }
//                 field("Work Center No."; Rec."Work Center No.")
//                 {
//                     Importance = Promoted;
//                     ApplicationArea = All;
//                     ToolTip = 'Specifies the work center number.';
//                     Editable = false;
//                 }
//                 field("Item No."; Rec."Item No.")
//                 {
//                     Importance = Promoted;
//                     ApplicationArea = All;
//                     ToolTip = 'Specifies the item being produced.';
//                     Editable = false;
//                 }
//                 field("Item Description"; Rec."Item Description")
//                 {
//                     ToolTip = 'Specifies the value of the Item Description field.', Comment = '%';
//                     Importance = Promoted;
//                     Editable = false;
//                     ApplicationArea = All;
//                 }

//                 field("Serial No."; Rec."Serial No.")
//                 {
//                     // Editable = false;
//                     ApplicationArea = all;
//                     trigger OnValidate()
//                     var
//                         myInt: Integer;
//                     begin
//                         ScannedMainComponent(rec."Serial No.");

//                     end;
//                 }

//             }

//             group(Quantities)
//             {
//                 Caption = 'Quantities';
//                 field("Production Order Quantity"; Rec."Production Order Quantity")
//                 {
//                     ApplicationArea = All;
//                     Visible = false;
//                     ToolTip = 'Specifies the original production order quantity.';
//                 }
//                 field("Received Quantity"; Rec."Received Quantity")
//                 {
//                     ApplicationArea = All;
//                     Visible = false;
//                     ToolTip = 'Specifies the quantity received from previous operation.';
//                 }
//                 field("Finished Quantity"; Rec."Finished Quantity")
//                 {
//                     ApplicationArea = All;
//                     Visible = false;
//                     ToolTip = 'Enter the quantity successfully finished in this operation.';
//                     Editable = false;
//                 }
//                 field("Output Quantity"; Rec."Output Quantity")
//                 {
//                     ApplicationArea = All;
//                     ToolTip = 'Specifies the output quantity (auto-calculated as Finished - Rejected).';
//                     Editable = IsItemSerialMandatory;
//                 }
//                 field("Rejected Quantity"; Rec."Rejected Quantity")
//                 {
//                     ApplicationArea = All;
//                     Editable = testDone;
//                     ToolTip = 'Enter the quantity rejected during this operation.';
//                 }

//             }

//             group(Times)
//             {
//                 Caption = 'Times';
//                 field("Setup Time"; Rec."Setup Time")
//                 {
//                     ApplicationArea = All;
//                     Editable = false;
//                     Visible = false;
//                     ToolTip = 'Specifies the setup time in min.';
//                 }
//                 field("Run Time"; Rec."Run Time")
//                 {
//                     ApplicationArea = All;
//                     Editable = false;
//                     ToolTip = 'Specifies the run time in min.';
//                 }
//                 field("Total Time"; Rec."Assembly Total Time")
//                 {
//                     ApplicationArea = All;
//                     ToolTip = 'Calculated total time (setup + run) in min.';
//                     Caption = 'Total Time';
//                     Editable = false;
//                 }
//                 field("Start Time"; Rec."Start Time")
//                 {
//                     ApplicationArea = All;
//                     ToolTip = 'Specifies when work started on this operation.';
//                     Editable = false;
//                 }
//                 field("End Time"; Rec."End Time")
//                 {
//                     ApplicationArea = All;
//                     ToolTip = 'Specifies when work ended on this operation.';
//                     Visible = false;
//                 }
//             }

//             // part(TimeLines; "Shop Time Sheet Lines")
//             // {
//             //     ApplicationArea = All;
//             //     SubPageLink = "Entry No." = field("Entry No.");
//             // }
//             part(Components; "Shop Component Tracking List")
//             {
//                 ApplicationArea = All;
//                 SubPageLink = "Entry No." = field("Entry No.");
//             }
//             part(TestLines; "Quality Test Results")
//             {
//                 ApplicationArea = All;
//                 SubPageLink = "Entry No." = field("Entry No.");
//                 Caption = 'Test Results';
//             }




//         }
//         area(factboxes)
//         {
//             part(Quatity; "Time Sheet Factbox")
//             {
//                 ApplicationArea = All;
//                 SubPageLink = "Entry No." = field("Entry No.");
//             }
//             part("Active License Plate"; "Time Sheet Active LP")
//             {
//                 Visible = IsLastOperation and IsPLRequired;
//                 SubPageLink = "Entry No." = field("Entry No.");
//                 ApplicationArea = All;
//             }
//             part("License Plate"; "IWX LP Line FactBox")
//             {
//                 ApplicationArea = All;
//                 SubPageLink = "No." = field("Item No."), Active = const(true), "Source No" = field("Production Order No.");
//                 Visible = IsLastOperation and IsPLRequired;
//             }
//         }
//     }

//     actions
//     {
//         area(Processing)
//         {
//             action(ClockIn)
//             {
//                 ApplicationArea = All;
//                 Caption = 'Clock In';
//                 Image = Start;
//                 ToolTip = 'Start tracking time for this operation.';
//                 Visible = (Rec.Status = Rec.Status::"In Progress") and (ISClockedIn);
//                 PromotedCategory = Process;
//                 Promoted = true;


//                 trigger OnAction()
//                 var
//                     TimeSheetLine: Record "Shop Time Sheet Line";
//                     function: Codeunit "Shop Floor Functions";
//                 begin
//                     TimeSheetLine.Init();
//                     TimeSheetLine."Entry No." := Rec."Entry No.";
//                     TimeSheetLine."Line No." := GetNextTimeLineNo();
//                     TimeSheetLine."Time Type" := TimeSheetLine."Time Type"::Run;
//                     TimeSheetLine."Start Time" := CurrentDateTime;
//                     TimeSheetLine.Insert(true);
//                     ValidateStartTime;
//                     function.CreateLedgerFromTimesheet(Rec);
//                 end;
//             }

//             action(ClockOut)
//             {
//                 ApplicationArea = All;
//                 Caption = 'Clock Out';
//                 PromotedCategory = Process;
//                 Promoted = true;
//                 Image = Stop;
//                 ToolTip = 'Stop tracking time for this operation.';
//                 Visible = (Rec.Status = Rec.Status::"In Progress") and (not ISClockedIn);

//                 trigger OnAction()
//                 var
//                     TimeSheetLine: Record "Shop Time Sheet Line";
//                     function: Codeunit "Shop Floor Functions";
//                 begin
//                     TimeSheetLine.SetRange("Entry No.", Rec."Entry No.");
//                     TimeSheetLine.SetRange("End Time", 0DT);
//                     if TimeSheetLine.FindFirst() then begin
//                         TimeSheetLine."End Time" := CurrentDateTime;
//                         if not (TimeSheetLine."Time Type" = TimeSheetLine."Time Type"::Setup) then
//                             TimeSheetLine.min := (TimeSheetLine."End Time" - TimeSheetLine."Start Time") / 60000; // Convert ms to min
//                         TimeSheetLine.Modify();

//                         // Update total times
//                         UpdateTotalTimes();
//                         function.CloseOpenLedger(rec."Employee No.", Rec."Entry No.");
//                     end;
//                 end;
//             }

//             action(ScanComponent)
//             {
//                 PromotedCategory = Process;
//                 Promoted = true;
//                 ApplicationArea = All;
//                 Caption = 'Scan Serial No.';
//                 Image = BarCode;
//                 ToolTip = 'Scan a component serial number for this operation.';
//                 Visible = (Rec.Status = Rec.Status::"In Progress");

//                 trigger OnAction()
//                 var
//                     ComponentTracking: Record "Shop Component Tracking";
//                     SerialNo: Code[50];
//                 begin
//                     SerialNo := EnterSerialNumber();
//                     if SerialNo = '' then
//                         exit;
//                     Rec.validate("Serial No.", SerialNo);
//                     rec.Modify(false);
//                     ScannedMainComponent(rec."Serial No.");

//                     // ComponentTracking.Init();
//                     // ComponentTracking."Entry No." := Rec."Entry No.";
//                     // ComponentTracking."Line No." := GetNextComponentLineNo();
//                     // ComponentTracking."Item No." := GetComponentItemNo(); // Implement based on BOM
//                     // ComponentTracking."Serial No." := SerialNo;
//                     // ComponentTracking."Quantity" := 1;
//                     // ComponentTracking."Scanned DateTime" := CurrentDateTime;
//                     // ComponentTracking.Insert(true);
//                 end;
//             }

//             action(Post)
//             {
//                 PromotedCategory = Process;
//                 Promoted = true;
//                 ApplicationArea = All;
//                 Caption = 'Finish';
//                 Image = Post;
//                 ToolTip = 'Finish the time sheet and production output.';
//                 Visible = (Rec.Status = Rec.Status::"In Progress");

//                 trigger OnAction()
//                 begin
//                     rec."Clock Out"();
//                     CheckIfTestRequired1;
//                     CheckIfLastOperationWithSerail;
//                     CheckLPRequirment;
//                     PostTimeSheetOutput();


//                     CurrPage.Close();
//                 end;
//             }
//             action(Approve)
//             {
//                 PromotedCategory = Process;
//                 Promoted = true;
//                 ApplicationArea = All;
//                 Caption = 'Approve';
//                 Image = Approve;
//                 ToolTip = 'Approve the time sheet and production output.';
//                 Visible = (Rec.Status = Rec.Status::Finished) and (ISSupervisor);

//                 trigger OnAction()
//                 begin
//                     CheckIfLastOperationWithSerail;
//                     PostTimeSheet();
//                     CurrPage.Close();
//                 end;
//             }
//             action("Open Test Card")
//             {
//                 image = ListPage;
//                 PromotedCategory = Process;
//                 Promoted = true;
//                 ApplicationArea = all;
//                 // Visible = false;
//                 trigger OnAction()
//                 var
//                     myInt: Integer;
//                     QualitytestCard: page "Quality Test Result Card";
//                     QualityTestHeader: Record "Quality Test Result Header";


//                 begin
//                     QualityTestHeader.Reset();
//                     QualityTestHeader.SetRange("Entry No.", Rec."Entry No.");
//                     QualitytestCard.SetTableView(QualityTestHeader);
//                     QualitytestCard.Run();
//                 end;
//             }

//             action("Lisence Plate")
//             {
//                 PromotedCategory = Process;
//                 Promoted = true;
//                 image = ListPage;
//                 ApplicationArea = all;
//                 Visible = false;
//                 trigger OnAction()
//                 var
//                     myInt: Integer;
//                 begin


//                 end;
//             }
//             action(CreateLicensePlate)
//             {
//                 Caption = 'Create License Plate';
//                 ToolTip = 'Creates a new License Plate Header for the current item.';
//                 Image = BarCode;
//                 Promoted = true;
//                 Visible = IsLastOperation and IsPLRequired;
//                 PromotedCategory = Process;
//                 ApplicationArea = all;

//                 trigger OnAction()
//                 begin
//                     CreateNewLicensePlateHeader();
//                 end;
//             }
//             action(AssignLicensePlate)
//             {
//                 Caption = 'Assign License Plate';
//                 ToolTip = 'Creates a new License Plate Line for the current item.';
//                 Image = Barcode;
//                 Promoted = true;
//                 Visible = false;
//                 PromotedCategory = Process;

//                 trigger OnAction()
//                 begin
//                     CreateLicensePlateLineForItem2();
//                 end;
//             }

//         }
//     }
//     var
//         IsLastOperation: Boolean;
//         IsPLRequired: Boolean;
//         IsItemSerialMandatory: Boolean;
//         ISClockedIn: Boolean;
//         ShopFloorEmployee: Record "Shop Floor Employee";
//         ActivityVisiblilty: Boolean;
//         SetupVisiblilty: Boolean;
//         ISSupervisor: Boolean;
//         testDone: Boolean;

//     trigger OnAfterGetCurrRecord()
//     var
//         Item: Record Item;
//         myInt: Integer;
//     begin
//         IsLastOperation := CheckIfLastOperation(Rec."Production Order No.");
//         IsPLRequired := CheckifItemPLRequired();
//         IsItemSerialMandatory := CheckifItemSerialMandatory();
//         ISClockedIn := CheckIfClockIn;
//         ActivityVisiblilty := rec."Is Activity";
//         SetupVisiblilty := rec."Is setup";
//         if ShopFloorEmployee.GetByUser(UserId()) then;
//         ISSupervisor := CheckIfSupervisor;
//         testDone := CheckIfTestRequired();
//     end;

//     trigger OnAfterGetRecord()
//     var
//         myInt: Integer;
//     begin
//         ActivityVisiblilty := rec."Is Activity";
//         SetupVisiblilty := rec."Is setup";
//     end;

//     trigger OnOpenPage()
//     begin
//         if ShopFloorEmployee.GetByUser(UserId()) then;
//         ActivityVisiblilty := rec."Is Activity";
//         CurrPage.Editable(rec.Status = rec.Status::"In Progress");
//     end;

//     local procedure GetNextTimeLineNo(): Integer
//     var
//         TimeSheetLine: Record "Shop Time Sheet Line";
//     begin
//         TimeSheetLine.SetRange("Entry No.", Rec."Entry No.");
//         if TimeSheetLine.FindLast() then
//             exit(TimeSheetLine."Line No." + 10000);
//         exit(10000);
//     end;

//     local procedure GetNextComponentLineNo(): Integer
//     var
//         ComponentTracking: Record "Shop Component Tracking";
//     begin
//         ComponentTracking.SetRange("Entry No.", Rec."Entry No.");
//         if ComponentTracking.FindLast() then
//             exit(ComponentTracking."Line No." + 10000);
//         exit(10000);
//     end;

//     local procedure EnterSerialNumber(): Code[50]
//     var
//         InputDialog: Page "Input Dialog";
//         SerialNo: Code[50];
//     begin
//         InputDialog.SetTitle('Scan Serial Number');
//         InputDialog.SetDescription('Please scan or enter the component serial number:');
//         InputDialog.SetText('');
//         InputDialog.GetSerial(rec."Entry No.");

//         if InputDialog.RunModal() = ACTION::OK then
//             exit(InputDialog.GetText());

//         exit('');
//     end;

//     procedure MandatoryEnterSerialNumber(): Code[50]
//     var
//         InputDialog: Page "Input Dialog";
//         SerialNo: Code[50];
//     begin
//         // SerialNo := EnterSerialNumber();
//         InputDialog.SetTitle('Scan Serial Number');
//         InputDialog.SetDescription('Please scan or enter the component serial number:');
//         InputDialog.SetText('');
//         Commit();
//         if InputDialog.RunModal() = ACTION::OK then
//             SerialNo := InputDialog.GetText();
//         if SerialNo = '' then
//             exit;
//         Rec."Serial No." := SerialNo;
//         rec.Modify();
//     end;

//     local procedure GetComponentItemNo(): Code[20]
//     var
//         ProdOrderComponent: Record "Prod. Order Component";
//     begin
//         // Implement logic to get component items based on production order BOM
//         // This is a simplified example
//         ProdOrderComponent.SetRange(Status, ProdOrderComponent.Status::Released);
//         ProdOrderComponent.SetRange("Prod. Order No.", Rec."Production Order No.");
//         if ProdOrderComponent.FindFirst() then
//             exit(ProdOrderComponent."Item No.");
//         exit('');
//     end;

//     local procedure UpdateTotalTimes()
//     var
//         TimeSheetLine: Record "Shop Time Sheet Line";
//         SetupTime: Decimal;
//         RunTime: Decimal;
//     begin
//         TimeSheetLine.SetRange("Entry No.", Rec."Entry No.");

//         // Calculate setup time
//         TimeSheetLine.SetRange("Time Type", TimeSheetLine."Time Type"::Setup);
//         if TimeSheetLine.FindSet() then
//             repeat
//                 SetupTime += TimeSheetLine.min;
//             until TimeSheetLine.Next() = 0;

//         // Calculate run time
//         TimeSheetLine.SetRange("Time Type", TimeSheetLine."Time Type"::Run);
//         if TimeSheetLine.FindSet() then
//             repeat
//                 RunTime += TimeSheetLine.min;
//             until TimeSheetLine.Next() = 0;

//         Rec."Setup Time" := SetupTime;
//         Rec.Validate("Run Time", RunTime);
//         Rec.Modify();
//     end;

//     local procedure CreateNewLicensePlateHeader()
//     var
//         LPHeader: Record "IWX LP Header";
//         LPHeader1: Record "IWX LP Header";
//         LPLine: Record "IWX LP Line";
//         NoSeriesMgt: Codeunit "No. Series";
//         LPNo: Code[20];
//     begin
//         LPHeader1.SetRange("Source No.", rec."Production Order No.");
//         LPHeader1.SetRange("Item No.", Rec."Item No.");
//         LPHeader1.SetRange(Active, true);
//         if LPHeader1.FindFirst() then begin
//             LPHeader1.Validate(Active, false);
//             LPLine.SetRange("License Plate No.", LPHeader1."No.");
//             // if LPLine.FindFirst() then begin
//             //     repeat
//             //         LPLine.Validate(Active, false);
//             //         LPLine.Modify();
//             //     until LPLine.next = 0;
//             // end;
//             LPHeader1.Modify();
//         end;
//         LPNo := NoSeriesMgt.GetNextNo('LPM LP', WorkDate());

//         // Create the License Plate Header
//         LPHeader.Init();
//         LPHeader."No." := LPNo;
//         LPHeader."Item No." := Rec."Item No.";
//         LPHeader.Description := Rec."Item Description";
//         LPHeader."Source Document" := LPHeader."Source Document"::"Prod. Order";
//         LPHeader."Source No." := Rec."Production Order No.";
//         LPHeader.Active := true;
//         LPHeader.Insert();
//         rec."License Plate" := LPHeader."No.";
//         rec.Modify();
//         Message('License Plate %1 created for Item %2.', LPNo, rec."Item No.");
//         // CreateLicensePlateLineForItem(LPNo);
//     end;

//     local procedure CheckIfLastOperation(OrderNo: Code[20]): Boolean
//     var
//         ProOrderRoutingLine: Record "Prod. Order Routing Line";
//         ProdOrder: Record "Production Order";
//     begin
//         ProdOrder.Reset();
//         ProdOrder.SetRange("No.", OrderNo);
//         if ProdOrder.FindFirst() then;
//         ProOrderRoutingLine.Reset();
//         ProOrderRoutingLine.SetRange("Routing No.", Rec."Routing No.");
//         if ProdOrder."Source Type" <> ProdOrder."Source Type"::Family then
//             ProOrderRoutingLine.SetRange("Routing Reference No.", rec."Line No.");
//         ProOrderRoutingLine.SetRange(Status, ProOrderRoutingLine.Status::Released);
//         ProOrderRoutingLine.SetRange("Prod. Order No.", Rec."Production Order No.");
//         if ProOrderRoutingLine.FindLast() then begin
//             if ProOrderRoutingLine."Operation No." = rec."Operation No." then begin
//                 exit(true);
//             end;

//         end;


//     end;

//     procedure CheckLPRequirment(): Boolean
//     var
//         Item: Record item;
//     begin
//         if CheckIfLastOperation(Rec."Production Order No.") then begin
//             if Item.get(rec."Item No.") then begin
//                 if Item."Output to License Plate" then
//                     CreateLicensePlateLineForItem2;
//             end;

//         end;
//     end;

//     local procedure CheckIfLastOperationWithSerail()
//     var
//         ProOrderRoutingLine: Record "Prod. Order Routing Line";
//     begin
//         ProOrderRoutingLine.Reset();
//         ProOrderRoutingLine.SetRange("Routing No.", Rec."Routing No.");
//         ProOrderRoutingLine.SetRange("Routing Reference No.", rec."Line No.");
//         ProOrderRoutingLine.SetRange(Status, ProOrderRoutingLine.Status::Released);
//         ProOrderRoutingLine.SetRange("Prod. Order No.", Rec."Production Order No.");
//         if ProOrderRoutingLine.FindLast() then begin
//             if ProOrderRoutingLine."Operation No." = rec."Operation No." then begin
//                 CheckifSerialMandatory;
//             end;

//         end;


//     end;

//     Local procedure CheckifSerialMandatory()
//     var
//         Itemtracking: Record "Item Tracking Code";
//         Item: Record Item;
//     begin
//         if item.get(rec."Item No.") then begin
//             if Itemtracking.get(Item."Item Tracking Code") then
//                 if Itemtracking."SN Manuf. Inbound Tracking" then
//                     rec.TestField("Serial No.");
//         end;
//     end;

//     Local procedure CheckifItemSerialMandatory(): Boolean
//     var
//         Itemtracking: Record "Item Tracking Code";
//         Item: Record Item;
//     begin
//         if item.get(rec."Item No.") then begin
//             if Itemtracking.get(Item."Item Tracking Code") then
//                 if Itemtracking."SN Manuf. Inbound Tracking" then
//                     exit(false)
//                 else
//                     exit(true)
//             else
//                 exit(true)
//         end;
//     end;

//     Local procedure CheckifItemPLRequired(): Boolean
//     var
//         Itemtracking: Record "Item Tracking Code";
//         Item: Record Item;
//     begin
//         if item.get(rec."Item No.") then begin
//             if Item."Output to License Plate" then
//                 exit(true)
//             else
//                 exit(false);
//         end;
//     end;

//     local procedure PostTimeSheet()
//     var
//         ProdOrderRoutingLine: Record "Prod. Order Routing Line";
//         ItemJournalLine: Record "Item Journal Line";
//         ItemJournalLine1: Record "Item Journal Line";
//         ItemJournalTemplate: Record "Item Journal Template";
//         ItemJournalBatch: Record "Item Journal Batch";
//         Functions: Codeunit "Shop Floor Functions";
//         ProdOrder: Record "Production Order";
//         WorkCenter: Record "Work Center";
//         ShopComponentsTracking: Record "Shop Component Tracking";
//     begin
//         WorkCenter.Reset();
//         WorkCenter.SetRange("No.", rec."Work Center No.");
//         if WorkCenter.FindFirst() then;
//         if ProdOrder.Get(ProdOrder.Status::Released, Rec."Production Order No.") then;
//         ShopComponentsTracking.Reset();
//         ShopComponentsTracking.SetRange("Entry No.", rec."Entry No.");
//         // if ShopComponentsTracking.FindSet() then begin
//         //     Functions.CreateConsumption(ShopComponentsTracking, rec."Production Order No.", rec."Line No.");
//         //     Functions.PostConsumptionJournal(rec."Production Order No.");
//         // end;
//         Functions.InitOutputJournal(ItemJournalLine);
//         // Functions.GenerateOutputJournal(ItemJournalLine, ProdOrder, Rec, IsLastOperation, false, WorkCenter."Assembly Work Center");//Remove the assembly workcenter process
//         Functions.GenerateOutputJournal(ItemJournalLine, ProdOrder, Rec, IsLastOperation, false, true);//Remove the assembly workcenter process
//         Functions.PostOutputJournal(rec."Production Order No.");


//         // Update time sheet status
//         Rec.Status := Rec.Status::Closed;
//         Rec."End Time" := CurrentDateTime;
//         rec."Posting Date" := Today;
//         Rec.Modify();

//         Message('Time sheet posted successfully.');
//     end;

//     local procedure PostTimeSheetOutput()
//     var
//         ProdOrderRoutingLine: Record "Prod. Order Routing Line";
//         ItemJournalLine: Record "Item Journal Line";
//         ItemJournalLine1: Record "Item Journal Line";
//         ItemJournalTemplate: Record "Item Journal Template";
//         ItemJournalBatch: Record "Item Journal Batch";
//         Functions: Codeunit "Shop Floor Functions";
//         ProdOrder: Record "Production Order";
//         WorkCenter: Record "Work Center";
//         ShopComponentsTracking: Record "Shop Component Tracking";
//     begin
//         WorkCenter.Reset();
//         WorkCenter.SetRange("No.", rec."Work Center No.");
//         if WorkCenter.FindFirst() then;
//         if ProdOrder.Get(ProdOrder.Status::Released, Rec."Production Order No.") then;
//         ShopComponentsTracking.Reset();
//         ShopComponentsTracking.SetRange("Entry No.", rec."Entry No.");
//         if ShopComponentsTracking.FindSet() then begin
//             repeat
//                 Functions.CreateConsumption(ShopComponentsTracking, rec."Production Order No.", rec."Line No.");
//                 Functions.PostConsumptionJournal(rec."Production Order No.");
//             until ShopComponentsTracking.Next() = 0;
//         end;
//         if not rec."Is Activity" then begin
//             Functions.InitOutputJournal(ItemJournalLine);
//             // Functions.GenerateOutputJournal(ItemJournalLine, ProdOrder, Rec, IsLastOperation, true, WorkCenter."Assembly Work Center");//Remove the assembly workcenter process
//             Functions.GenerateOutputJournal(ItemJournalLine, ProdOrder, Rec, IsLastOperation, true, true);//Remove the assembly workcenter process
//             Functions.PostOutputJournal(rec."Production Order No.");
//             Functions.FinishRouting(rec);
//         end;

//         // Update time sheet status
//         Rec.Status := Rec.Status::Finished;
//         Rec."End Time" := CurrentDateTime;
//         rec."Posting Date" := Today;
//         Rec.Modify();

//         Message('Time sheet posted successfully.');
//     end;

//     local procedure CreateLicensePlateLineForItem(LPNo: code[20])
//     var
//         LPHeader: Record "IWX LP Header";
//         LPLine: Record "IWX LP Line";
//         Item: Record item;
//         IsHandled: Boolean;
//     begin
//         LPLine.Init();
//         LPLine."License Plate No." := LPNo;
//         LPLine."Line No." := GetNextLPLineNo(LPNo);
//         LPLine.Type := LPLine.Type::Item;
//         LPLine."No." := rec."Item No.";
//         LPLine.Description := rec."Item Description";
//         if item.get(rec."Item No.") then
//             LPLine."Unit of Measure Code" := item."Base Unit of Measure";
//         LPLine.Quantity := Rec."Output Quantity";
//         LPLine.validate("Serial No.", rec."Serial No.");

//         LPLine.Insert();
//         Rec."License Plate" := LPNo;
//         Rec.Modify();

//         Message('License Plate Line created for Item %1 under License Plate %2.', Rec."Item No.", LPNo);
//     end;

//     local procedure CreateLicensePlateLineForItem2()
//     var
//         LPHeader: Record "IWX LP Header";
//         LPLine: Record "IWX LP Line";
//         LPLine1: Record "IWX LP Line";
//         IsHandled: Boolean;
//     begin
//         LPHeader.SetRange("Item No.", Rec."Item No.");
//         LPHeader.SetRange("Source No.", rec."Production Order No.");
//         LPHeader.SetRange(Active, true);
//         if LPHeader.FindFirst() then begin
//             LPLine1.Reset();
//             LPLine1.SetRange("License Plate No.", LPHeader."No.");
//             LPLine1.SetRange("Serial No.", rec."Serial No.");
//             if LPLine1.FindFirst() then begin
//                 if LPLine1.Quantity = rec."Output Quantity" then
//                     exit
//                 else begin
//                     LPLine1.Quantity := rec."Output Quantity";
//                     LPLine1.Modify();
//                 end;
//             end
//             else begin
//                 LPLine.Init();
//                 LPLine."License Plate No." := LPHeader."No.";
//                 LPLine."Line No." := GetNextLPLineNo(LPHeader."No.");
//                 LPLine.Type := LPLine.Type::Item;
//                 LPLine."No." := rec."Item No.";
//                 LPLine.Description := rec."Item Description";
//                 LPLine."Source No" := LPHeader."Source No.";
//                 // LPLine.validate(Quantity, Rec."Output Quantity");
//                 // LPLine.validate("Serial No.", rec."Serial No.");
//                 if Rec."Serial No." <> '' then
//                     LPLine.Quantity := 1
//                 else
//                     LPLine.Quantity := rec."Output Quantity";
//                 LPLine."Serial No." := rec."Serial No.";
//                 LPLine.Insert();
//                 LPLine.Quantity := 1;
//                 Rec.Modify();
//             end;

//             Message('License Plate Line created for Item %1 under License Plate %2.', Rec."Item No.", LPHeader."No.");
//         end
//         else
//             Error('There is no active license Plate for the Item, Please Create one');
//     end;

//     local procedure GetNextLPLineNo(LPNo: Code[20]): Integer
//     var
//         LPLine: Record "IWX LP Line";
//     begin
//         LPLine.SetRange("License Plate No.", LPNo);
//         if LPLine.FindLast() then
//             exit(LPLine."Line No." + 10000) // Standard BC line increment
//         else
//             exit(10000);
//     end;

//     procedure ValidateStartTime()
//     var
//         TimeSheetLine1: Record "Shop Time Sheet Line";
//     begin
//         TimeSheetLine1.Reset();
//         TimeSheetLine1.SetRange("Entry No.", rec."Entry No.");
//         TimeSheetLine1.SetRange("Time Type", TimeSheetLine1."Time Type"::Run);
//         if TimeSheetLine1.FindFirst() then
//             Rec.Validate("Start Time", TimeSheetLine1."Start Time");
//     end;

//     Local procedure CheckIfClockIn(): Boolean;
//     var
//         TimeSheetLine1: Record "Shop Time Sheet Line";
//     begin
//         TimeSheetLine1.Reset();
//         TimeSheetLine1.SetRange("Entry No.", rec."Entry No.");
//         TimeSheetLine1.SetRange("Time Type", TimeSheetLine1."Time Type"::Run);
//         if TimeSheetLine1.FindLast() then begin
//             if TimeSheetLine1."End Time" = 0DT then
//                 exit(false)
//             else
//                 exit(true);
//         end
//         else
//             exit(false);
//     end;

//     local procedure CheckIfSupervisor(): Boolean
//     var
//         ShopFloorEmployee: Record "Shop Floor Employee";
//     begin
//         if ShopFloorEmployee.GetByUser(UserId()) then
//             exit(ShopFloorEmployee."Role Type" = ShopFloorEmployee."Role Type"::Supervisor);
//         exit(false);
//     end;

//     procedure CheckIfTestRequired(): Boolean;
//     var
//         QualtyResultHeader: Record "Quality Test Result Header";
//         QualityResult: Record "Quality Test Result";
//     begin
//         QualtyResultHeader.Reset();
//         QualtyResultHeader.SetRange("Entry No.", rec."Entry No.");
//         QualtyResultHeader.SetRange("Test required", true);
//         if QualtyResultHeader.FindFirst() then begin
//             QualityResult.SetRange("Entry No.", QualtyResultHeader."Entry No.");
//             if QualityResult.FindFirst() then begin
//                 repeat
//                     if (QualityResult."Pass/Fail Result" = QualityResult."Pass/Fail Result"::" ") then
//                         exit(false)
//                 until QualityResult.next = 0;
//             end;
//         end;
//         exit(true);

//     end;

//     procedure CheckIfTestRequired1()
//     var
//         QualtyResultHeader: Record "Quality Test Result Header";
//         QualityResult: Record "Quality Test Result";
//     begin
//         QualtyResultHeader.Reset();
//         QualtyResultHeader.SetRange("Entry No.", rec."Entry No.");
//         // QualtyResultHeader.SetRange("Test required", true);
//         if QualtyResultHeader.FindFirst() then begin
//             QualityResult.SetRange("Entry No.", QualtyResultHeader."Entry No.");
//             QualityResult.SetRange(Mandatory, true);
//             if QualityResult.FindFirst() then begin
//                 repeat
//                     if (QualityResult."Pass/Fail Result" = QualityResult."Pass/Fail Result"::" ") then
//                         Error('This Item Did not Run the test');
//                 until QualityResult.next = 0;
//             end;
//         end;

//     end;

//     Procedure ScannedMainComponent(SerialNo: Code[50])
//     var
//         Item: Record Item;
//         ProductionBOMLine: Record "Production BOM Line";
//         ProductionBOMLine1: Record "Production BOM Line";
//         ShopComponentTracking: Record "Shop Component Tracking";
//     begin
//         Item.reset;
//         Item.SetRange("No.", rec."Item No.");
//         IF item.FindFirst() then begin
//             ProductionBOMLine.Reset();
//             ProductionBOMLine.SetRange("Production BOM No.", Item."Production BOM No.");
//             ProductionBOMLine.SetRange("Main COmponent", true);
//             if ProductionBOMLine.FindFirst() then begin
//                 repeat
//                     ShopComponentTracking.Reset();
//                     ShopComponentTracking.SetRange("Entry No.", Rec."Entry No.");
//                     ShopComponentTracking.SetRange("Item No.", ProductionBOMLine."No.");
//                     if ShopComponentTracking.FindFirst() then
//                         ShopComponentTracking.Validate("Serial No.", SerialNo);
//                     ShopComponentTracking.Modify();
//                 until ProductionBOMLine.next = 0;
//             end;
//             ProductionBOMLine.Reset();
//             ProductionBOMLine.SetRange("Production BOM No.", Item."Production BOM No.");
//             ProductionBOMLine.SetRange(Type, ProductionBOMLine.Type::"Production BOM");
//             if ProductionBOMLine.FindSet() then begin
//                 repeat
//                     ProductionBOMLine1.Reset();
//                     ProductionBOMLine1.SetRange("Production BOM No.", ProductionBOMLine."No.");
//                     ProductionBOMLine1.SetRange("Main COmponent", true);
//                     if ProductionBOMLine1.FindFirst() then begin
//                         repeat
//                             ShopComponentTracking.Reset();
//                             ShopComponentTracking.SetRange("Entry No.", Rec."Entry No.");
//                             ShopComponentTracking.SetRange("Item No.", ProductionBOMLine1."No.");
//                             if ShopComponentTracking.FindFirst() then begin
//                                 ShopComponentTracking.Validate("Serial No.", SerialNo);
//                                 ShopComponentTracking.Modify();
//                             end
//                         until ProductionBOMLine1.next = 0;
//                     end;
//                 until ProductionBOMLine.next = 0;
//             end;

//         end;

//     end;

// }