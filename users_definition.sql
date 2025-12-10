-- users definition

create role 'cinema_info_reader';

grant select on test_kino.* to 'cinema_info_reader';

create user 'cinema_sell_sys'@'localhost' identified by 'cinema_sell_sys_password';

grant 'cinema_info_reader' to 'cinema_sell_sys'@'localhost';
grant insert, update on test_kino.tickets to  'cinema_sell_sys'@'localhost';
grant insert on test_kino.ticketdiscounts to 'cinema_sell_sys'@'localhost';