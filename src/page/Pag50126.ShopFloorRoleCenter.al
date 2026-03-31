page 50126 "Shop Floor Role Center"
{
    PageType = RoleCenter;
    ApplicationArea = All;
    Caption = 'Shop Floor Terminal';


    layout
    {
        area(RoleCenter)
        {
            part(Headline; "Headline RC ShopFloor")
            {
                ApplicationArea = All;
            }
            part(ShopFloorCues; "Shop Floor Cues")
            {
                ApplicationArea = All;
                Caption = 'My Dashboard';
            }
            part(Unfinished; "Unfinished Time Sheet")
            {
                ApplicationArea = all;
            }
        }
    }

    actions
    {
        area(Embedding)
        {
            action(ViewMyTasks)
            {
                ApplicationArea = All;
                Caption = 'View My Tasks';
                Image = ListPage;
                RunObject = Page "Dispatch List";
                // RunPageLink = "Assigned User ID" = field("User ID");//to-do
                ToolTip = 'View and manage your assigned production tasks.';
            }
            action(ViewMyTasks2)
            {
                ApplicationArea = All;
                Caption = 'View My Tasks New';
                Image = ListPage;
                Visible = false;
                RunObject = Page "ONT Shopfloor Dispatch List";
                // RunPageLink = "Assigned User ID" = field("User ID");//to-do
                ToolTip = 'View and manage your assigned production tasks.';
            }
            action(LogTime)
            {
                ApplicationArea = All;
                Caption = 'Log Time';
                Image = Timesheet;
                RunObject = Page "Shop Time Sheet List";
                ToolTip = 'Record your work hours and output.';
            }
            // action(PerformQualityCheck)
            // {
            //     ApplicationArea = All;
            //     Caption = 'Perform Quality Check';
            //     Image = CheckList;
            //     RunObject = Page "Quality Test Results";
            //     ToolTip = 'Record or review quality test results.';
            // }
            action("Unfinished Time Sheets")
            {
                ApplicationArea = All;
                Caption = 'Unfinished Time Sheets';
                Image = Timesheet;
                RunObject = Page "Unfinished Time Sheet";
                ToolTip = 'Record your work hours and output.';
            }
            action("Shop Floor Activities")
            {
                ApplicationArea = All;
                Caption = 'Shop Floor Activities';
                Image = CheckList;
                RunObject = Page "Shop Floor Activities";
            }
            action("Approval list")
            {
                ApplicationArea = All;
                Caption = 'Log Time To Approve';
                Image = Timesheet;
                RunObject = Page "Approval Time Sheet List";
                ToolTip = 'Record your work hours and output.';
            }
            action("Assembly Shifts")
            {
                ApplicationArea = all;
                Caption = 'On-Shift Operators';
                RunObject = page "Shop Assembly shift Card";

            }
            action("Start Shift")
            {
                ApplicationArea = all;
                Visible = false;
                RunObject = Page "Worker Input Dialog";
            }
        }
        area(Sections)
        {
            group(MyWork)
            {
                Caption = 'My Work';
                Image = Production;
                action(MyProductionOrders)
                {
                    ApplicationArea = All;
                    Caption = 'My Production Orders';
                    Image = List;
                    RunObject = Page "Released Production Orders";
                    //RunPageLink = "Assigned User ID" = field("User ID"); //to-do
                    ToolTip = 'View your production orders.';
                }
            }
        }
        area(Creation)
        {
            // action(NewTimeEntry)
            // {
            //     ApplicationArea = All;
            //     Caption = 'New Time Entry';
            //     Image = NewTimesheet;
            //     RunObject = Page "Shop Time Sheet Card";
            //     RunPageMode = Create;
            //     ToolTip = 'Log a new time entry for your work.';
            // }
            // action(NewQualityCheck)
            // {
            //     ApplicationArea = All;
            //     Caption = 'New Quality Test';
            //     Image = NewDocument;
            //     RunObject = Page "Quality Test Registration";
            //     RunPageMode = Create;
            //     ToolTip = 'Start a new quality test for your work.';
            // }
        }
    }
    procedure Refrech()
    begin
        CurrPage.Update();
    end;


}