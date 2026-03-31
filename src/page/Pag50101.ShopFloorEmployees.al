page 50101 "Shop Floor Employees"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Shop Floor Employee";
    Caption = 'Shop Floor Employees';
    CardPageId = "Shop Floor Employee Card";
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
                field("Employee No."; Rec."Employee No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the related employee record.';
                }
                field("Direct Supervisor"; Rec."Team Leader")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the direct supervisor of the employee.';
                }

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

            action("Print Emplyee Badge")
            {
                ApplicationArea = All;
                Caption = 'Print Emplyee Badge';
                Image = Print;

                trigger OnAction()
                var
                    LPHeader: Record "Shop Floor Employee";
                begin
                    LPHeader.SetRange("No.", rec."No.");
                    if LPHeader.FindFirst() then
                        report.run(report::"Shop Floor Employee QR", false, false, LPHeader);
                end;
            }
            action("Employee Ledger")
            {
                ApplicationArea = All;
                Caption = 'Employee Ledger';
                Image = Ledger;
                ToolTip = 'Open the ShopFloor Employee Ledger.';
                trigger OnAction()
                var
                    myInt: Integer;
                    ShopEmpLedgers: page "ShopFloor Employee Ledger List";
                    ShopEmpLedger: Record "ShopFloor Employee Ledgers";
                begin
                    ShopEmpLedger.SetRange("Employee No.", Rec."No.");
                    ShopEmpLedgers.SetTableView(ShopEmpLedger);
                    ShopEmpLedgers.Editable(false);
                    ShopEmpLedgers.RunModal();

                end;
            }
            action("Change Supervisor")
            {
                ApplicationArea = All;
                Caption = 'Log to Team Leader';
                Image = Edit;
                RunObject = Page "Shop Floor supervisor";
            }
        }
    }
}