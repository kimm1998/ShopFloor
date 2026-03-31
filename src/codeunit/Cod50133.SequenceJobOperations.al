codeunit 50133 "Sequence Job Operations"
{
    procedure skipSquenceJob()
    begin
        if CountedNo < SequenceNo then begin
            CountedNo += 1;
            UpdateEmployeeCurrentSequence();
            StartOperation;

        end
        // else
        //     Error('No more sequence jobs to process.');
    end;

    procedure UpdateEmployeeCurrentSequence()
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        ShopFloorEmployee2: Record "Shop Floor Employee";
        ShopEmployeeNo: code[20];
        Lastsquence: Integer;
        squenceInt: Integer;
        LastEmployeeSequenceJobsRec: Record "Employee Sequence Jobs";
        EmployeeSequenceJobsRec: Record "Employee Sequence Jobs";
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then begin
            if ShopFloorEmployee."Active Employee user" <> '' then
                if ShopFloorEmployee1.get(ShopFloorEmployee."Active Employee user") then begin
                    squenceInt := ShopFloorEmployee1."Current Sequence";
                    ShopEmployeeNo := ShopFloorEmployee1."No.";
                end
                else begin
                    squenceInt := ShopFloorEmployee."Current Sequence";
                    ShopEmployeeNo := ShopFloorEmployee."No.";
                end;

            LastEmployeeSequenceJobsRec.SetRange("Employee No.", ShopEmployeeNo);
            LastEmployeeSequenceJobsRec.SetAscending("sequence", true);
            if LastEmployeeSequenceJobsRec.FindLast() then
                Lastsquence := LastEmployeeSequenceJobsRec.sequence;
            if ShopFloorEmployee2.get(ShopEmployeeNo) then;
            EmployeeSequenceJobsRec.SetRange("Employee No.", ShopEmployeeNo);
            EmployeeSequenceJobsRec.SetRange("sequence", squenceInt);
            if EmployeeSequenceJobsRec.FindFirst() then begin

                if squenceInt < Lastsquence then begin
                    ShopFloorEmployee2."Current Sequence" := squenceInt + 1;
                    ShopFloorEmployee2.Modify();
                end
                else begin
                    ShopFloorEmployee2."Current Sequence" := 1;
                    ShopFloorEmployee2.Modify();
                end;


            end
            else begin
                ShopFloorEmployee2."Current Sequence" := 1;
                ShopFloorEmployee2.Modify();
            end;

        end;
        SequenceNo := Lastsquence;
    end;

    procedure StartOperation()
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ShopTimeSheet: Record "Shop Time Sheet";
        ShopTimeSheet1: Record "Shop Time Sheet";
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        // ShopTimeSHeetCard: page "Shop Time Sheet Card";
        ShopAssemblySHeetCard: page "Shop assembly Sheet Card";
        Item: Record Item;
        Itemtracking: Record "Item Tracking Code";
        QTManagment: Codeunit "Quality Test Management";
        ShopSetup: Record "Shop Floor Setup";
        TimeSheetLine: Record "Shop Time Sheet Line";
        ShopActivity: Record "Shop Floor Activity";
        WorkCenter: Record "Work Center";
        EmployeeSequenceJobsRec: Record "Employee Sequence Jobs";
        ShopEmployeeNo: code[20];
        squenceInt: Integer;
        LPHeader: Record "IWX LP Header";
        LPNO: Code[20];
    begin

        ShopSetup.get;
        if ShopActivity.Get(ShopSetup."Production Activity Code") then;

        if not ShopFloorEmployee.GetByUser(UserId()) then
            Error('No shop floor employee record found for current user.');
        if ShopFloorEmployee1.get(ShopFloorEmployee."Active Employee user") then begin
            if ShopFloorEmployee1."Team Leader" <> '' then
                Error('You can''t Create a time sheet. please check with your supervisor.');
        end else
            If ShopFloorEmployee."Team Leader" <> '' then
                Error('You can''t Create a time sheet. please check with your supervisor.');



        if ShopFloorEmployee."Active Employee user" <> '' then
            if ShopFloorEmployee1.get(ShopFloorEmployee."Active Employee user") then begin
                ShopEmployeeNo := ShopFloorEmployee1."No.";
                squenceInt := ShopFloorEmployee1."Current Sequence";
            end
            else begin
                ShopEmployeeNo := ShopFloorEmployee."No.";
                squenceInt := ShopFloorEmployee."Current Sequence";
            end;
        EmployeeSequenceJobsRec.SetRange("Employee No.", ShopEmployeeNo);
        EmployeeSequenceJobsRec.SetRange("sequence", squenceInt);
        if EmployeeSequenceJobsRec.FindFirst() then begin

            EmployeeSequenceJobsRec.CalcFields(EmployeeSequenceJobsRec."Production Order Quantity", EmployeeSequenceJobsRec."Finished Quantity", EmployeeSequenceJobsRec."Received Quantity");
            if not CheckIfFirstOperation(EmployeeSequenceJobsRec."Production Order No.", EmployeeSequenceJobsRec) then
                if not (EmployeeSequenceJobsRec."Received Quantity" > EmployeeSequenceJobsRec."Finished Quantity") then
                    Error('There is no available quatity received');
            if EmployeeSequenceJobsRec."Production Order Quantity" <= EmployeeSequenceJobsRec."Finished Quantity" then
                skipSquenceJob();
            WorkCenter.Reset();
            WorkCenter.SetRange("No.", EmployeeSequenceJobsRec."Work Center No.");
            if WorkCenter.FindFirst() then;
            ShopTimeSheet.Init();
            if ShopFloorEmployee."Active Employee user" <> '' then begin
                ShopTimeSheet."Employee No." := ShopFloorEmployee."Active Employee user";
                ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
            end
            else begin
                ShopTimeSheet."Employee No." := ShopFloorEmployee."No.";
                ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
            end;
            ShopTimeSheet."Production Order No." := EmployeeSequenceJobsRec."Production Order No.";
            ShopTimeSheet."Routing No." := EmployeeSequenceJobsRec."Routing No.";
            ShopTimeSheet."Operation No." := EmployeeSequenceJobsRec."Operation No.";
            ShopTimeSheet."Line No." := EmployeeSequenceJobsRec."Line No.";
            ShopTimeSheet."Work Center No." := EmployeeSequenceJobsRec."Work Center No.";

            ShopTimeSheet."Item No." := EmployeeSequenceJobsRec."Item No.";
            ShopTimeSheet.Status := ShopTimeSheet.Status::"In Progress";
            TimeSheetLine.Init();
            ShopTimeSheet."Item Description" := EmployeeSequenceJobsRec."Item Description";
            ShopTimeSheet."Createed From Dispatch" := true;
            ShopTimeSheet."Previous Operation No." := EmployeeSequenceJobsRec."Previous Operation No.";
            ShopTimeSheet."Setup UOM" := EmployeeSequenceJobsRec."Setup UOM";
            ShopTimeSheet."Activity Code" := ShopSetup."Production Activity Code";
            ShopTimeSheet."Activity Description" := ShopActivity.Description;
            ShopTimeSheet."routing Link Code" := EmployeeSequenceJobsRec."routing Link Code";
            ShopTimeSheet."Is Assembly" := true;
            if item.get(EmployeeSequenceJobsRec."Item No.") then begin
                if Itemtracking.get(Item."Item Tracking Code") then
                    if Itemtracking."SN Manuf. Inbound Tracking" then
                        ShopTimeSheet."Output Quantity" := 0;//output quatitiy is now 0
            end;
            ShopTimeSheet.Insert(true);
            LPHeader.Reset();
            LPHeader.SetRange("ONT Source No", ShopTimeSheet."Production Order No.");
            LPHeader.SetRange("Item No.", ShopTimeSheet."Item No.");
            LPHeader.SetRange(Active, true);
            if LPHeader.FindFirst() then begin
                LPNO := LPHeader."No.";
                ShopTimeSheet."License Plate" := LPNO;
                ShopTimeSheet.Modify();
            end;



            ShopTimeSheet."Clock IN"();

            ProdOrderRoutingLine.SetRange(Status, EmployeeSequenceJobsRec.Status);
            ProdOrderRoutingLine.SetRange("Prod. Order No.", EmployeeSequenceJobsRec."Production Order No.");
            ProdOrderRoutingLine.SetRange("Routing Reference No.", EmployeeSequenceJobsRec."Line No.");
            ProdOrderRoutingLine.SetRange("Routing No.", EmployeeSequenceJobsRec."Routing No.");
            ProdOrderRoutingLine.SetRange("Operation No.", EmployeeSequenceJobsRec."Operation No.");
            if ProdOrderRoutingLine.FindFirst() then begin
                ProdOrderRoutingLine."Time Sheet Entry No." := ShopTimeSheet."Entry No.";
                ProdOrderRoutingLine.Modify();
            end;
            QTManagment.AssignTestToSTS(ShopTimeSheet);
            ShopSetup.get;
            CreateShopComponent(EmployeeSequenceJobsRec."Production Order No.", EmployeeSequenceJobsRec."Line No.", ShopTimeSheet."Entry No.", EmployeeSequenceJobsRec."Routing Link Code");
            Commit();
            OpenTimeSheet(ShopTimeSheet);
        end;
    end;

    local procedure CheckIfFirstOperation(OrderNo: Code[20]; EmployeeSequenceJobsRec: Record "Employee Sequence Jobs"): Boolean
    var
        ProOrderRoutingLine: Record "Prod. Order Routing Line";
        ProdOrder: Record "Production Order";
    begin
        ProdOrder.Reset();
        ProdOrder.SetRange("No.", OrderNo);
        if ProdOrder.FindFirst() then begin

        end;
        ProOrderRoutingLine.Reset();
        ProOrderRoutingLine.SetRange("Routing No.", EmployeeSequenceJobsRec."Routing No.");
        if ProdOrder."Source Type" <> ProdOrder."Source Type"::Family then
            ProOrderRoutingLine.SetRange("Routing Reference No.", EmployeeSequenceJobsRec."Line No.");
        ProOrderRoutingLine.SetRange(Status, ProOrderRoutingLine.Status::Released);
        ProOrderRoutingLine.SetRange("Prod. Order No.", EmployeeSequenceJobsRec."Production Order No.");
        if ProOrderRoutingLine.FindFirst() then begin
            if ProOrderRoutingLine."Operation No." = EmployeeSequenceJobsRec."Operation No." then begin
                exit(true);
            end;

        end;


    end;

    procedure CreateShopComponent(ProdOrderNo: Code[20]; ProdOrderLineNo: Integer; EntryNo: Integer; RoutingLinkCode: code[10])
    var
        ProdOrderComponent: Record "Prod. Order Component";
        ShopComponentTracking: Record "Shop Component Tracking";
        LineNo: Integer;
    begin
        ProdOrderComponent.SetRange("Prod. Order No.", ProdOrderNo);
        ProdOrderComponent.SetRange("Prod. Order Line No.", ProdOrderLineNo);
        ProdOrderComponent.SetRange(Status, ProdOrderComponent.Status::Released);
        ProdOrderComponent.Setfilter("Flushing Method", '%1|%2', ProdOrderComponent."Flushing Method"::Manual, ProdOrderComponent."Flushing Method"::"Pick + Manual");
        ProdOrderComponent.SetRange("Routing Link Code", RoutingLinkCode);

        if ProdOrderComponent.FindSet() then begin
            repeat
                ShopComponentTracking.Init();
                ShopComponentTracking."Entry No." := EntryNo;
                ShopComponentTracking."Line No." := ProdOrderComponent."Line No.";
                ShopComponentTracking."Item No." := ProdOrderComponent."Item No.";
                ShopComponentTracking.Quantity := ProdOrderComponent."Qty. per Unit of Measure";
                ShopComponentTracking."Bin Code" := ProdOrderComponent."Bin Code";

                if not ShopComponentTracking.Insert() then
                    ShopComponentTracking.Modify();

                LineNo += 10000;
            until ProdOrderComponent.Next() = 0;
        end;
    end;

    local procedure OpenTimeSheet(var ShopTimeSheet: Record "Shop Time Sheet")
    var
        ShopTimeSHeetCard: page "Shop assembly Sheet Card";
        ShopAssemblySHeetCard: page "Shop assembly Sheet Card";
    begin
        if ShopTimeSheet."Is Assembly" then begin
            ShopAssemblySHeetCard.SetRecord(ShopTimeSheet);
            if ShopAssemblySHeetCard.RunModal() = Action::OK then;
        end
        else begin
            ShopTimeSHeetCard.SetRecord(ShopTimeSheet);
            if ShopTimeSHeetCard.RunModal() = Action::OK then;
        end;

    end;

    procedure CheckifnextsequenceExist(): Boolean
    var
        EmployeeSequenceJobsRec: Record "Employee Sequence Jobs";
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        ShopEmployeeNo: code[20];
        squenceInt: Integer;
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then begin
            if ShopFloorEmployee."Active Employee user" <> '' then
                if ShopFloorEmployee1.get(ShopFloorEmployee."Active Employee user") then begin
                    ShopEmployeeNo := ShopFloorEmployee1."No.";
                    squenceInt := ShopFloorEmployee1."Current Sequence";
                end
                else begin
                    ShopEmployeeNo := ShopFloorEmployee."No.";
                    squenceInt := ShopFloorEmployee."Current Sequence";
                end;
            EmployeeSequenceJobsRec.SetRange("Employee No.", ShopEmployeeNo);
            if EmployeeSequenceJobsRec.FindFirst() then begin
                repeat
                    EmployeeSequenceJobsRec.CalcFields(EmployeeSequenceJobsRec."Production Order Quantity", EmployeeSequenceJobsRec."Finished Quantity", EmployeeSequenceJobsRec."Received Quantity");
                    if EmployeeSequenceJobsRec."Production Order Quantity" >= EmployeeSequenceJobsRec."Finished Quantity" then
                        exit(true);
                until EmployeeSequenceJobsRec.Next() = 0;
                if not Confirm('No more sequence jobs available. Do you want to Create the simular Time sheet?', false) then
                    exit(false)
                else
                    exit(true);
            end;
        end;
        exit(false);
    end;

    procedure CreateSameTimeSheet(timesheet: Record "Shop Time Sheet")
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
        Item: Record Item;
        Itemtracking: Record "Item Tracking Code";
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        QTManagment: Codeunit "Quality Test Management";
        ShopSetup: Record "Shop Floor Setup";
        ShopTimeSheet: Record "Shop Time Sheet";
        LPHeader: Record "IWX LP Header";
        LPNO: Code[20];
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then begin




            ShopTimeSheet.Init();
            if ShopFloorEmployee."Active Employee user" <> '' then begin
                ShopTimeSheet."Employee No." := ShopFloorEmployee."Active Employee user";
                ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
            end
            else begin
                ShopTimeSheet."Employee No." := ShopFloorEmployee."No.";
                ShopTimeSheet."Team Leader" := ShopFloorEmployee."Team Leader";
            end;
            ShopTimeSheet."Production Order No." := timesheet."Production Order No.";
            ShopTimeSheet."Routing No." := timesheet."Routing No.";
            ShopTimeSheet."Operation No." := timesheet."Operation No.";
            ShopTimeSheet."Line No." := timesheet."Line No.";
            ShopTimeSheet."Work Center No." := timesheet."Work Center No.";

            ShopTimeSheet."Item No." := timesheet."Item No.";
            ShopTimeSheet.Status := ShopTimeSheet.Status::"In Progress";
            ShopTimeSheet."Item Description" := timesheet."Item Description";
            ShopTimeSheet."Createed From Dispatch" := true;
            ShopTimeSheet."Previous Operation No." := timesheet."Previous Operation No.";
            ShopTimeSheet."Setup UOM" := timesheet."Setup UOM";
            ShopTimeSheet."Is Assembly" := true;
            ShopTimeSheet."Routing Link Code" := timesheet."Routing Link Code";
            if item.get(timesheet."Item No.") then begin
                if Itemtracking.get(Item."Item Tracking Code") then
                    if Itemtracking."SN Manuf. Inbound Tracking" then
                        ShopTimeSheet."Output Quantity" := 0;//output quatitiy is now 0
            end;
            ShopTimeSheet.Insert(true);
            LPHeader.Reset();
            LPHeader.SetRange("ONT Source No", ShopTimeSheet."Production Order No.");
            LPHeader.SetRange("Item No.", ShopTimeSheet."Item No.");
            LPHeader.SetRange(Active, true);
            if LPHeader.FindFirst() then begin
                LPNO := LPHeader."No.";
                ShopTimeSheet."License Plate" := LPNO;
                ShopTimeSheet.Modify();
            end;
            ShopTimeSheet."Clock IN"();
            ProdOrderRoutingLine.SetRange(Status, ProdOrderRoutingLine.Status::Released);
            ProdOrderRoutingLine.SetRange("Prod. Order No.", timesheet."Production Order No.");
            ProdOrderRoutingLine.SetRange("Routing Reference No.", timesheet."Line No.");
            ProdOrderRoutingLine.SetRange("Routing No.", timesheet."Routing No.");
            ProdOrderRoutingLine.SetRange("Operation No.", timesheet."Operation No.");
            if ProdOrderRoutingLine.FindFirst() then begin
                ProdOrderRoutingLine."Time Sheet Entry No." := ShopTimeSheet."Entry No.";
                ProdOrderRoutingLine.Modify();
            end;
            QTManagment.AssignTestToSTS(ShopTimeSheet);
            ShopSetup.get;
            CreateShopComponent(timesheet."Production Order No.", timesheet."Line No.", ShopTimeSheet."Entry No.", timesheet."Routing Link Code");
            Commit();
            OpenTimeSheet(ShopTimeSheet);
        end;
    end;

    var
        SequenceNo: Integer;
        CountedNo: Integer;
}