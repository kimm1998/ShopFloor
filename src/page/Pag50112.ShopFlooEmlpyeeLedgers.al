page 50112 "ShopFloor Employee Ledger List"
{
    PageType = List;
    ApplicationArea = all;
    SourceTable = "ShopFloor Employee Ledgers";
    Caption = 'ShopFloor Employee Ledger';
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }

                field("Employee No."; Rec."Employee No.")
                {
                    ApplicationArea = All;
                }

                field("Employee Name"; Rec."Employee Name")
                {
                    ApplicationArea = All;
                }
                field("Timesheet Entry No."; Rec."Timesheet Entry No.")
                {
                    ApplicationArea = All;
                }

                field("Serial No."; Rec."Serial No.")
                {
                    ApplicationArea = All;
                }

                field("Production No."; Rec."Production No.")
                {
                    ApplicationArea = All;
                }

                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                }

                field("Start Date Time"; Rec."Start Date Time")
                {
                    ApplicationArea = All;
                }

                field("End Date Time"; Rec."End Date Time")
                {
                    ApplicationArea = All;
                }


            }
        }
    }
    actions
    {
        area(processing)
        {
            action(clocout)
            {
                ApplicationArea = All;
                Caption = 'Clock Out';
                Image = ClockOut;
                ToolTip = 'Clock out the selected employee ledger entry';

                trigger OnAction()
                begin
                    rec."End Date Time" := currentdatetime;
                    rec.modify(true);
                end;
            }
        }
    }
}
