page 50150 "Shop Floor supervisor"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Shop Floor Employee";
    Caption = 'Shop Floor Supervisor';
    // CardPageId = "Shop Floor Employee Card";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number of the shop floor employee.';
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the name of the shop floor employee.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {

            action("Start")
            {
                ApplicationArea = All;
                Caption = 'Start';
                Image = Start;
                PromotedCategory = Process;
                Promoted = true;

                trigger OnAction()
                var
                    ShopFloorEmployee: Record "Shop Floor Employee";
                    ShopFloorEmployee1: Record "Shop Floor Employee";
                    shopfloorFunc: Codeunit "Shop Floor Functions";
                begin
                    if ShopFloorEmployee.GetByUser(UserId()) then begin
                        ShopFloorEmployee1.SetRange("No.", ShopFloorEmployee."Active Employee user");
                        if ShopFloorEmployee1.FindFirst() then begin
                            ShopFloorEmployee1.Validate("Team Leader", rec."No.");
                            ShopFloorEmployee1.Modify();
                            shopfloorFunc.CreateOperatorTimeSheet;
                            CurrPage.Close();
                        end;
                    end;
                end;
            }
        }
    }
    trigger OnOpenPage()
    var
        myInt: Integer;
    begin
        rec.SetRange("Role Type", rec."Role Type"::"Team Leader");

    end;
}