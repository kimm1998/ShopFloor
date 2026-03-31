codeunit 50130 ONTGetEmployeeWOrkCeter
{
    trigger OnRun()
    begin
        GetEmployeeWorkCenter;
    end;

    procedure GetEmployeeWorkCenter()
    var
        shopEmployee: Record "Shop Floor Employee";
        shopEmployeeGrp: Record "Shop Floor Employee group";
        workcenters: Record "Work Center";
        ProdOrderRoutingLine: Record "Prod. Order Routing Line";
    begin
        shopEmployee.Reset();
        if shopEmployee.Findset() then begin
            repeat
                if shopEmployeeGrp.get(shopEmployee."Employee Group Code") then begin
                    ProdOrderRoutingLine.SetView(shopEmployeeGrp."Dispatch Filter");
                    if ProdOrderRoutingLine.FindFirst() then begin
                        shopEmployee."Work Center No." := ProdOrderRoutingLine."Work Center No.";
                        shopEmployee.Modify();
                    end;
                end;
            until shopEmployee.next = 0;

        end;

    end;

    var
        myInt: Integer;
}