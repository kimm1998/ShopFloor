page 50102 "Shop Floor Employee Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "Shop Floor Employee";
    Caption = 'Shop Floor Employee';
    DelayedInsert = true;
    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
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
                field("Employee No."; Rec."Employee No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the related employee record.';
                }
                field("Employee Group Code"; Rec."Employee Group Code")
                {
                    ApplicationArea = all;
                }
            }

            group(WorkAssignment)
            {
                Caption = 'Work Assignment';
                field("Role Type"; Rec."Role Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this employee is an Operator, Supervisor, or Manager.';
                }
                field("User ID"; Rec."User ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Business Central user account for this employee.';
                }

            }

            group(Status)
            {
                Caption = 'Status';
                field("Clock Status"; Rec."Clock Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the current clock status of the employee.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(clearTeamLeader)
            {
                ApplicationArea = All;
                Caption = 'Clear Team Leader';
                Image = Clear;

                trigger OnAction()
                var
                begin

                    Rec.Validate("Team Leader", '');
                    Rec.Modify();
                end;
            }

        }

    }
}