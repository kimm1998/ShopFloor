page 50142 "Shop Floor Cues"
{
    PageType = CardPart;
    ApplicationArea = All;
    Caption = 'My Shop Floor Dashboard';
    SourceTable = "Shop Floor Cue";
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            cuegroup("My Shop Floor")
            {
                Caption = 'My Shop Floor';
                ShowCaption = true;

                field("Assigned Tasks"; AssignedTasks)
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Dispatch List";
                    Caption = 'Liste des Bons de Production ';
                    ToolTip = 'Shows assigned tasks. Click to view.';
                    Style = Strong;
                    trigger OnDrillDown()
                    var
                        DispatchList: Page "Dispatch List";
                    begin
                        DispatchList.RunModal();
                    end;
                }
                field("Liste des Codes Indirecte"; Activities)
                {
                    ApplicationArea = All;
                    Caption = 'Liste des Codes Indirecte';
                    ToolTip = 'Shows assigned tasks. Click to view.';

                    Style = Strong;
                    trigger OnDrillDown()
                    var
                        ShopFloorActivities: Page "Shop Floor Activities";
                        ShopFloorActivity: Record "Shop Floor Activity";
                    begin
                        //add filter to show only indirect codes
                        ShopFloorActivity.SetRange("Production Order Required", false);
                        ShopFloorActivities.SetTableView(ShopFloorActivity);
                        ShopFloorActivities.RunModal();

                    end;
                }
                field("Start Shift"; Shifts)//to remove
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows assigned tasks. Click to view.';
                    Style = Strong;
                    Visible = false;
                    trigger OnDrillDown()
                    var
                        WorkerInput: Page "Worker Input Dialog";
                        HLRC: page "Headline RC ShopFloor";
                    begin
                        WorkerInput.istakeover(false);
                        WorkerInput.RunModal();
                        CurrPage.Update();
                        HLRC.Refrech();
                    end;
                }
                field("Take Over"; Shifts)
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows assigned tasks. Click to view.';

                    Style = Strong;
                    trigger OnDrillDown()
                    var
                        HLRC: page "Headline RC ShopFloor";
                        WorkerInput: Page "Worker Input Dialog";
                        UnfinishedTimeSheet: page "Unfinished Time Sheet";
                    begin
                        WorkerInput.istakeover(true);
                        WorkerInput.RunModal();
                        HLRC.Refrech();
                        UnfinishedTimeSheet.ApplyEmployeeFilter();
                        CurrPage.Update();

                    end;
                }
                field("Log to Team Leader"; LogToTeamLeader)
                {
                    ApplicationArea = All;
                    Caption = 'Log to Team Leader';
                    ToolTip = 'Log to your team leader.';

                    Style = Strong;
                    trigger OnDrillDown()
                    var
                        ShopFloorSupervisor: Page "Shop Floor supervisor";
                    begin
                        ShopFloorSupervisor.RunModal();
                        CurrPage.Update();
                    end;
                }
                field(EndShift;EndShift)
                {
                    ApplicationArea = All;
                    Caption = 'End Shift';
                    ToolTip = 'End your shift.';

                    Style = Strong;
                    trigger OnDrillDown()
                    var
                        ShopFloorFunctions: Codeunit "Shop Floor Functions";
                        shopfloorEmployee: Record "Shop Floor Employee";
                    begin
                        ShopFloorFunctions.EndShift();
                        CurrPage.Update();
                    end;
                }
                field("Tasks Completed Today"; Rec."Tasks Completed Today")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Shop Time Sheet List";
                    Style = Favorable;
                    Visible = false;
                }
                field("Tasks Approved Today"; Rec."Tasks Approved Today")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Shop Time Sheet List";
                    Visible = false;
                    Style = Strong;
                }
                field("Efficiency"; Rec."Efficiency")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows efficiency (%).';
                    Visible = false;
                    StyleExpr = EfficiencyStyle;
                }
                field(ClockOut; ClockOut)//to remove
                {
                    ApplicationArea = All;
                    Caption = 'End Shift';
                    Visible = false;
                    ToolTip = 'Stop tracking time for this operation.';

                    trigger OnDrillDown()
                    var
                        SelectedRecs: Record "Shop Floor Employee";
                        AssemblyWorkers: Record "Assembly Workers Lines";
                        ShopFloorEmployee: Record "Shop Floor Employee";
                        ShopEmployee: Record "Shop Floor Employee";
                    begin
                        if ShopFloorEmployee.GetByUser(UserId()) then;

                        AssemblyWorkers.SetRange("Employee No.", ShopFloorEmployee."Active Employee user");
                        AssemblyWorkers.SetRange("End Time", 0DT);
                        if AssemblyWorkers.FindFirst() then begin
                            AssemblyWorkers."End Time" := CurrentDateTime;
                            AssemblyWorkers.Modify();
                            ShopEmployee.SetRange("No.", ShopFloorEmployee."No.");
                            if ShopEmployee.FindFirst() then begin
                                ShopEmployee."Is Active" := false;
                                ShopEmployee."Shift Status" := ShopEmployee."Shift Status"::"Off Duty";
                                ShopEmployee.Modify();
                            end
                        end;
                    end;
                }
            }
        }
    }

    var
        EfficiencyStyle: Text;

    trigger OnOpenPage()
    var
        ShopFloorCue: Record "Shop Floor Cue";
    begin
        if not ShopFloorCue.Get() then begin
            ShopFloorCue.Init();
            ShopFloorCue."Primary Key" := '';
            ShopFloorCue.Insert(true);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    var
        DispatchListLine: Record "Dispatch List Line" temporary;
        ShopFloorEmployee: Record "Shop Floor Employee";
        DispatchList: Page "Dispatch List";
        EfficiencyMgt: Codeunit "Efficiency Management";
        FiletManagment: Codeunit "ShopFloor User Filter Mngement";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        ShopFloorEmployee2: Record "Shop Floor Employee";
        ShopEmployeeNo: Code[20];
    begin

        if ShopFloorEmployee.GetByUser(UserId()) then;
        if ShopFloorEmployee1.GetByUser(UserId()) then begin
            if ShopFloorEmployee1."Active Employee user" <> '' then
                if ShopFloorEmployee2.get(ShopFloorEmployee1."Active Employee user") then begin
                    ShopEmployeeNo := ShopFloorEmployee2."No.";
                end
                else begin
                    ShopEmployeeNo := ShopFloorEmployee."No.";
                end;
        end;
        Rec.SetFilter("Employee No. Filter", ShopEmployeeNo);
        Rec.SetRange("Date Filter", WorkDate());
        Rec.CalcFields("Active Tasks", "Assigned Tasks", "Tasks Completed Today", "Tasks Approved Today");
        DispatchListLine.SetRange("User ID", UserId);
        AssignedTasks := 0;
        DispatchList.LoadDispatchList(DispatchListLine);
        FiletManagment.ApplyDispatchListFilter(DispatchListLine, ShopEmployeeNo);
        AssignedTasks := DispatchListLine.Count;
    end;

    trigger OnAfterGetRecord()
    begin
        EfficiencyStyle := '';
        if Rec."Efficiency" < 50 then
            EfficiencyStyle := 'Unfavorable'
        else if Rec."Efficiency" >= 80 then
            EfficiencyStyle := 'Favorable'
        else
            EfficiencyStyle := 'Ambiguous';
    end;

    var
        AssignedTasks: Integer;
        Activities: Integer;
        Shifts: Integer;
        ClockOut: Integer;
        LogToTeamLeader: Integer;
        EndShift : Integer;
}