page 50103 "Shop Floor Employee Groups"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Shop Floor Employee Group";
    Caption = 'Shop Floor Employee Groups';
    CardPageId = "Shop Floor Employee Group Card";

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Code"; Rec."Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the code for the employee group.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the description of the employee group.';
                }
                field("Supervisor No."; Rec."Supervisor No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the supervisor for this employee group.';
                }

                field("Routing Filter"; Rec."Dispatch Filter")
                {
                    ApplicationArea = all;
                }
            }
        }
        area(FactBoxes)
        {

            part(Visibility; "Prod. Order Visibility Factbox")
            {
                ApplicationArea = All;
                SubPageLink = "Group Code" = field("Code");
            }
        }
    }

    actions
    {
        area(Processing)
        {

            action(ManageVisibility)
            {
                ApplicationArea = All;
                Caption = 'Manage Visibility';
                Image = Filter;
                RunObject = Page "Prod. Order Visibility List";
                RunPageLink = "Group Code" = field("Code");
                ToolTip = 'Manage which production orders this group can access.';
            }
        }
    }
}