page 50128 "Headline RC Shop Floor"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = Administration;
    Caption = 'Shop Floor Headline';

    layout
    {
        area(Content)
        {
            group(Control19)
            {
                ShowCaption = false;
                field(HeadlineText; GetHeadlineText())
                {
                    ApplicationArea = All;
                    Caption = ' ';
                    ToolTip = 'Shop floor status information';
                    Style = Strong;
                }
                field(PerformanceText; GetPerformanceText())
                {
                    ApplicationArea = All;
                    Caption = ' ';
                    ToolTip = 'Performance information';
                }
            }
        }
    }

    local procedure GetHeadlineText(): Text
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then begin
            case ShopFloorEmployee."Clock Status" of
                ShopFloorEmployee."Clock Status"::"Clocked Out":
                    exit('You are currently clocked out');
                ShopFloorEmployee."Clock Status"::"Clocked In":
                    exit('You are clocked in and working');
                ShopFloorEmployee."Clock Status"::"On Break":
                    exit('You are currently on break');
            end;
        end;
        exit('Welcome to Shop Floor Terminal');
    end;

    local procedure GetPerformanceText(): Text
    var
        Efficiency: Decimal;
    begin
        Efficiency := GetEfficiency();
        if Efficiency = 0 then
            exit('No performance data available for today');

        if Efficiency >= 100 then
            exit(StrSubstNo('Great work! Your efficiency is %1% (Above target)', Efficiency))
        else
            exit(StrSubstNo('Your efficiency is %1% (Target: 100%)', Efficiency));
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