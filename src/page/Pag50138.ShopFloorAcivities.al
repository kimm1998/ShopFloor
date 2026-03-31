page 50138 "Shop Floor Activities"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Shop Floor Activity";
    Caption = 'Shop Floor Activities';

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Code"; Rec."Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the code for the shop floor activity';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the description of the shop floor activity';
                }
                field("Production Order Required"; Rec."Production Order Required")
                {
                    ToolTip = 'Specifies the value of the Production Order Required field.', Comment = '%';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action("Start Activity")
            {
                ApplicationArea = All;
                Caption = 'Start Activity';
                Image = Start;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Start the selected shop floor operation and create a timesheet entry';

                trigger OnAction()
                begin
                    CreateTimeSheet();
                    CurrPage.Close();
                end;
            }
        }
    }
    trigger OnOpenPage()
    var
        myInt: Integer;
    begin
        isSupervisor := CheckIfSupervisor;
        CurrPage.Editable(isSupervisor);

    end;

    local procedure CreateTimeSheet()
    var
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
        ShopTimeSheet: Record "Shop Time Sheet";
        ShopTimeSheet1: Record "Shop Time Sheet";
        ShopFloorEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee1: Record "Shop Floor Employee";
        ShopTimeSHeetCard: page "Shop Activity TimeSheet Card";
    begin

        if not ShopFloorEmployee.GetByUser(UserId()) then
            Error('No shop floor employee record found for current user.');

        ShopTimeSheet.Init();
        if ShopFloorEmployee."Active Employee user" <> '' then
            ShopTimeSheet."Employee No." := ShopFloorEmployee."Active Employee user"
        else
            ShopTimeSheet."Employee No." := ShopFloorEmployee."No.";
        if ShopFloorEmployee1.get(ShopFloorEmployee."Active Employee user") then
            ShopTimeSheet."Team Leader" := ShopFloorEmployee1."Team Leader";
        ShopTimeSheet."Activity Code" := Rec.Code;
        ShopTimeSheet."Activity Description" := Rec.Description;
        ShopTimeSheet."Start Time" := CurrentDateTime;
        ShopTimeSheet."Is Activity" := true;
        ShopTimeSheet.Status := ShopTimeSheet.Status::"In Progress";

        ShopTimeSheet.Insert(true);
        ShopTimeSHeetCard.SetRecord(ShopTimeSheet);
        ShopTimeSHeetCard."Clock In"();
        // ShopTimeSHeetCard.Run();
        CurrPage.Close();
    end;

    local procedure CheckIfSupervisor(): Boolean
    var
        ShopFloorEmployee: Record "Shop Floor Employee";
    begin
        if ShopFloorEmployee.GetByUser(UserId()) then
            exit(ShopFloorEmployee."Role Type" = ShopFloorEmployee."Role Type"::"Team Leader");
        exit(false);
    end;

    trigger OnAfterGetCurrRecord()
    var
        myInt: Integer;
    begin
        isSupervisor := CheckIfSupervisor;
        CurrPage.Editable(isSupervisor);


    end;

    var
        isSupervisor: Boolean;

}