page 50149 "Shop Assembly shift Card" //to remove
{
    PageType = list;
    ApplicationArea = All;
    UsageCategory = Tasks;
    SourceTable = "Shop Floor Employee";
    Caption = 'On-Shift Operators';
    RefreshOnActivate = true;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                Caption = 'General';

                field("No."; Rec."No.")
                {
                    ToolTip = 'Specifies the employee number.';
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        myInt: Integer;
                    begin
                        CurrPage.Update();

                    end;
                }
                field("Employee Name"; Rec.Name)
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                    ToolTip = 'Specifies the employee Name.';
                    Editable = false;
                }
                field("Work Center No."; Rec."Work Center No.")
                {
                    Importance = Promoted;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the work center number.';
                    Editable = false;
                }
                field("Shift Status"; Rec."Shift Status")
                {
                    ApplicationArea = all;
                    Editable = false;
                    Caption = 'Status';
                }
            }





        }
    }

    actions
    {
        area(Processing)
        {
            action(ClockIn)
            {
                ApplicationArea = All;
                Caption = 'Start Shift';
                Image = Start;
                ToolTip = 'Start tracking time for this operation.';
                Visible = (Rec."Shift Status" = rec."Shift Status"::"Off Duty");
                PromotedCategory = Process;
                Promoted = true;


                trigger OnAction()
                var
                    SelectedRecs: Record "Shop Floor Employee";
                    ShopEmployee: Record "Shop Floor Employee";
                    AssemblyWorkers: Record "Assembly Workers Lines";
                begin
                    CurrPage.SetSelectionFilter(SelectedRecs);
                    if SelectedRecs.FindSet() then
                        repeat
                            AssemblyWorkers.Init();
                            AssemblyWorkers."Employee No." := Rec."No.";
                            AssemblyWorkers."Work Center" := rec."Work Center No.";
                            AssemblyWorkers."Line No." := GetNextTimeLineNo();
                            AssemblyWorkers."Start Time" := CurrentDateTime;
                            AssemblyWorkers.Insert(true);
                            ShopEmployee.SetRange("No.", Rec."No.");
                            if ShopEmployee.FindFirst() then begin
                                ShopEmployee."Is Active" := true;
                                ShopEmployee."Shift Status" := ShopEmployee."Shift Status"::Active;
                                ShopEmployee.Modify();
                            end
                        until SelectedRecs.Next() = 0;
                end;
            }

            action(ClockOut)
            {
                ApplicationArea = All;
                Caption = 'End Shift';
                PromotedCategory = Process;
                Promoted = true;
                Image = Stop;
                ToolTip = 'Stop tracking time for this operation.';
                Visible = (Rec."Shift Status" = rec."Shift Status"::Active);

                trigger OnAction()
                var
                    SelectedRecs: Record "Shop Floor Employee";
                    AssemblyWorkers: Record "Assembly Workers Lines";
                    ShopEmployee: Record "Shop Floor Employee";
                begin
                    CurrPage.SetSelectionFilter(SelectedRecs);
                    if SelectedRecs.FindSet() then
                        repeat
                            AssemblyWorkers.SetRange("Employee No.", Rec."No.");
                            AssemblyWorkers.SetRange("End Time", 0DT);
                            if AssemblyWorkers.FindFirst() then begin
                                AssemblyWorkers."End Time" := CurrentDateTime;
                                AssemblyWorkers.Modify();
                                ShopEmployee.SetRange("No.", Rec."No.");
                                if ShopEmployee.FindFirst() then begin
                                    ShopEmployee."Is Active" := false;
                                    ShopEmployee."Shift Status" := ShopEmployee."Shift Status"::"Off Duty";
                                    ShopEmployee.Modify();
                                end
                            end;
                        until SelectedRecs.Next() = 0;
                end;
            }
            action("Take A Break")
            {
                ApplicationArea = All;
                Caption = 'Start Break';
                PromotedCategory = Process;
                Promoted = true;
                Image = Stop;
                ToolTip = 'Stop tracking time for this operation.';
                Visible = (Rec."Shift Status" = rec."Shift Status"::Active);

                trigger OnAction()
                var
                    SelectedRecs: Record "Shop Floor Employee";
                    ShopEmployee: Record "Shop Floor Employee";
                    AssemblyWorkers: Record "Assembly Workers Lines";
                begin
                    CurrPage.SetSelectionFilter(SelectedRecs);
                    if SelectedRecs.FindSet() then
                        repeat
                            AssemblyWorkers.SetRange("Employee No.", Rec."No.");
                            AssemblyWorkers.SetRange("End Time", 0DT);
                            if AssemblyWorkers.FindFirst() then begin
                                AssemblyWorkers."End Time" := CurrentDateTime;
                                AssemblyWorkers.Modify();
                                ShopEmployee.SetRange("No.", Rec."No.");
                                if ShopEmployee.FindFirst() then begin
                                    ShopEmployee."Is Active" := false;
                                    ShopEmployee."Shift Status" := ShopEmployee."Shift Status"::Break;
                                    ShopEmployee.Modify();
                                end
                            end;
                        until SelectedRecs.Next() = 0;
                end;
            }
            action("End Break")
            {
                ApplicationArea = All;
                Caption = 'End Break';
                Image = Start;
                ToolTip = 'Start tracking time for this operation.';
                Visible = (Rec."Shift Status" = rec."Shift Status"::Break);
                PromotedCategory = Process;
                Promoted = true;


                trigger OnAction()
                var
                    SelectedRecs: Record "Shop Floor Employee";
                    ShopEmployee: Record "Shop Floor Employee";
                    AssemblyWorkers: Record "Assembly Workers Lines";
                begin
                    CurrPage.SetSelectionFilter(SelectedRecs);
                    if SelectedRecs.FindSet() then
                        repeat
                            AssemblyWorkers.Init();
                            AssemblyWorkers."Employee No." := Rec."No.";
                            AssemblyWorkers."Work Center" := rec."Work Center No.";
                            AssemblyWorkers."Line No." := GetNextTimeLineNo();
                            AssemblyWorkers."Start Time" := CurrentDateTime;
                            AssemblyWorkers.Insert(true);
                            ShopEmployee.SetRange("No.", Rec."No.");
                            if ShopEmployee.FindFirst() then begin
                                ShopEmployee."Is Active" := true;
                                ShopEmployee."Shift Status" := ShopEmployee."Shift Status"::Active;
                                ShopEmployee.Modify();
                            end
                        until SelectedRecs.Next() = 0;
                end;
            }

            action("Open Workers details")
            {
                ApplicationArea = All;
                Image = OpenWorksheet;
                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()
                var
                    myInt: Integer;
                    ShopLines: page "Assembly Workers Lines";
                    ShopTimeSheetLine: Record "Assembly Workers Lines";
                begin
                    ShopTimeSheetLine.SetRange("Employee No.", Rec."No.");
                    ShopLines.SetTableView(ShopTimeSheetLine);
                    ShopLines.Editable(false);
                    ShopLines.RunModal();

                end;
            }






        }
    }
    var
        IsLastOperation: Boolean;
        IsItemSerialMandatory: Boolean;
        ISClockedIn: Boolean;
        ShopFloorEmployee: Record "Shop Floor Employee";
        ActivityVisiblilty: Boolean;
        SetupVisiblilty: Boolean;
        ISSupervisor: Boolean;

    trigger OnAfterGetCurrRecord()
    var
        Item: Record Item;
        myInt: Integer;
    begin
        ISClockedIn := CheckIfClockIn;

        if ShopFloorEmployee.GetByUser(UserId()) then;
        ISSupervisor := CheckIfSupervisor;
    end;

    trigger OnAfterGetRecord()
    var
        myInt: Integer;
    begin
    end;

    Local procedure CheckIfClockIn(): Boolean;
    var
        TimeSheetLine1: Record "Assembly Workers Lines";
    begin
        TimeSheetLine1.Reset();
        TimeSheetLine1.SetRange("Employee No.", Rec."No.");
        if TimeSheetLine1.FindLast() then begin
            if TimeSheetLine1."End Time" = 0DT then
                exit(true)
            else
                exit(false);
        end
        else
            exit(false);
    end;

    local procedure CheckIfSupervisor(): Boolean
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then
            exit(ShopFloorEmployee."Role Type" = ShopFloorEmployee."Role Type"::"Team Leader");
        exit(false);
    end;

    local procedure GetNextTimeLineNo(): Integer
    var
        TimeSheetLine: Record "Assembly Workers Lines";
    begin
        TimeSheetLine.SetRange("Employee No.", Rec."No.");
        if TimeSheetLine.FindLast() then
            exit(TimeSheetLine."Line No." + 10000);
        exit(10000);
    end;

    trigger OnOpenPage()
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        Filter: text;
    begin
        Filter := '';
        if ShopFloorEmployee.GetByUser(UserId()) then begin

            rec.FilterGroup(2);
            rec.SetFilter("Work Center No.", ShopFloorEmployee."Work Center No.");
            rec.FilterGroup(0);
        end;
    end;

}