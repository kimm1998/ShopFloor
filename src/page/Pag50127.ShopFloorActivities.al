page 50127 "Shop Floor Status"
{
    PageType = CardPart;
    UsageCategory = Administration;
    SourceTable = "Shop Floor Employee";
    Caption = 'Shop Floor Status';

    layout
    {
        area(Content)
        {
            group(Control19)
            {
                ShowCaption = false;
                group("Current Shift")
                {
                    Caption = 'Current Shift';
                    field(CurrentStatus; GetCurrentStatus())
                    {
                        ApplicationArea = All;
                        Caption = 'Status';
                        ToolTip = 'Your current work status.';
                        Style = Strong;
                    }
                    field(CurrentOperation; GetCurrentOperation())
                    {
                        ApplicationArea = All;
                        Caption = 'Current Operation';
                        ToolTip = 'Operation you are currently working on.';
                    }
                    field(TimeElapsed; GetTimeElapsed())
                    {
                        ApplicationArea = All;
                        Caption = 'Time Elapsed';
                        ToolTip = 'Time spent on current operation.';
                    }
                }
                group("Performance")
                {
                    Caption = 'Performance';
                    field(CompletedToday; GetCompletedToday())
                    {
                        ApplicationArea = All;
                        Caption = 'Completed Today';
                        ToolTip = 'Operations completed today.';
                    }
                    field(Efficiency; GetEfficiency())
                    {
                        ApplicationArea = All;
                        Caption = 'Efficiency';
                        ToolTip = 'Your efficiency rating for today.';
                        DecimalPlaces = 1 : 1;
                    }
                }
            }
        }
    }

    local procedure GetCurrentStatus(): Text
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then
            exit(Format(ShopFloorEmployee."Clock Status"));
        exit('Not Clocked In');
    end;

    local procedure GetCurrentOperation(): Text
    var
        ShopTimeSheet: Record "Shop Time Sheet";
    begin
        ShopTimeSheet.SetRange("Employee No.", GetEmployeeNo());
        ShopTimeSheet.SetRange(Status, ShopTimeSheet.Status::"In Progress");
        if ShopTimeSheet.FindFirst() then
            exit(StrSubstNo('%1 - %2', ShopTimeSheet."Production Order No.", ShopTimeSheet."Operation No."));
        exit('No active operation');
    end;

    local procedure GetTimeElapsed(): Text
    var
        ShopTimeSheet: Record "Shop Time Sheet";
        TimeSpan: Duration;
        Hours: Integer;
        Minutes: Integer;
        Seconds: Integer;
    begin
        ShopTimeSheet.SetRange("Employee No.", GetEmployeeNo());
        ShopTimeSheet.SetRange(Status, ShopTimeSheet.Status::"In Progress");
        if ShopTimeSheet.FindFirst() then begin
            TimeSpan := CurrentDateTime - ShopTimeSheet."Start Time";
            Hours := TimeSpan div 3600000;
            Minutes := (TimeSpan mod 3600000) div 60000;
            Seconds := (TimeSpan mod 60000) div 1000;
            exit(StrSubstNo('%1h %2m %3s', Hours, Minutes, Seconds));
        end;
        exit('00:00:00');
    end;

    local procedure GetCompletedToday(): Integer
    var
        ShopTimeSheet: Record "Shop Time Sheet";
        EndDateTime: DateTime;
    begin
        EndDateTime := CreateDateTime(CalcDate('<1D>', Today), 235959T);

        ShopTimeSheet.SetRange("Employee No.", GetEmployeeNo());
        ShopTimeSheet.SetRange(Status, ShopTimeSheet.Status::"Finished");
        ShopTimeSheet.SetRange("End Time", CreateDateTime(Today, Time), EndDateTime);
        exit(ShopTimeSheet.Count());
    end;

    local procedure GetEfficiency(): Decimal
    var
        ShopTimeSheet: Record "Shop Time Sheet";
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        TotalStandardTime: Decimal;
        TotalActualTime: Decimal;
        EndDateTime: DateTime;
    begin
        EndDateTime := CreateDateTime(CalcDate('<1D>', Today), 235959T);

        ShopTimeSheet.SetRange("Employee No.", GetEmployeeNo());
        ShopTimeSheet.SetRange(Status, ShopTimeSheet.Status::"Finished");
        ShopTimeSheet.SetRange("End Time", CreateDateTime(Today, Time), EndDateTime);

        if ShopTimeSheet.FindSet() then
            repeat
                if ProdOrderRoutingLine.Get(
                    ProdOrderRoutingLine.Status::Released,
                    ShopTimeSheet."Production Order No.",
                    ShopTimeSheet."Routing No.",
                    ShopTimeSheet."Operation No.",
                    ShopTimeSheet."Line No.") then begin
                    TotalStandardTime += ProdOrderRoutingLine."Setup Time" + ProdOrderRoutingLine."Run Time";
                    TotalActualTime += ShopTimeSheet."Setup Time" + ShopTimeSheet."Run Time";
                end;
            until ShopTimeSheet.Next() = 0;

        if TotalActualTime = 0 then
            exit(0);

        exit((TotalStandardTime / TotalActualTime) * 100);
    end;

    local procedure GetEmployeeNo(): Code[20]
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then
            exit(ShopFloorEmployee."No.");
        exit('');
    end;
}