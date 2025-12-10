SET @succ = false;
call try_reserve_ticket('0001234571', 'ВГ', 'ФД-2025120501237', '2025-12-05 18:00:00', 3, 7, 15, false, @succ);
select @succ;