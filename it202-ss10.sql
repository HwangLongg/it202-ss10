/* ================================================================

================================================================
*/

-- =============================================================
-- b1 [bài tập 1] thao tác đơn giản với view
-- =============================================================

-- 2) tạo view hiển thị người dùng họ "nguyễn"
create or replace view view_users_firstname as
select user_id, username, full_name, email, created_at
from users
where full_name like 'nguyễn%';

-- 3) hiển thị lại view vừa tạo
select * from view_users_firstname;

-- 4) thêm nhân viên mới họ "nguyễn" và kiểm tra view
insert into users (username, full_name, email, created_at) 
values ('nguyenvana', 'nguyễn văn a', 'ana@gmail.com', now());

select * from view_users_firstname; -- nhân viên mới sẽ xuất hiện ở đây

-- 5) xóa nhân viên vừa thêm và kiểm tra lại
delete from users where username = 'nguyenvana';

select * from view_users_firstname; -- nhân viên đã bị xóa khỏi view


-- =============================================================
-- b2 [bài tập 2] thực hiện phép join trong view
-- =============================================================

-- 2) tạo view thống kê tổng số bài viết của từng người dùng
create or replace view view_user_post as
select user_id, count(post_id) as total_user_post
from posts
group by user_id;

-- 3) hiển thị lại view để kiểm chứng
select * from view_user_post;

-- 4) kết hợp view với bảng users để lấy tên đầy đủ
select u.full_name, v.total_user_post
from users u
left join view_user_post v on u.user_id = v.user_id;


-- =============================================================
-- b3 [bài tập 3] tải, import database và truy vấn cơ bản
-- =============================================================

-- 2) truy vấn tìm user ở hà nội (kiểm tra hiệu năng khi chưa có index)
explain analyze 
select * from users where hometown = 'hà nội';

-- 3) tạo chỉ mục cho cột hometown
create index idx_hometown on users(hometown);

-- 4) chạy lại truy vấn để so sánh kết quả
explain analyze 
select * from users where hometown = 'hà nội';

-- 6) xóa chỉ mục sau khi thực hành
drop index idx_hometown on users;


-- =============================================================
-- b4 [bài tập 4] thực hành với các loại chỉ mục
-- =============================================================

-- 2) tạo chỉ mục phức hợp (composite index)
-- kiểm tra trước khi tạo index
explain analyze
select post_id, content, created_at
from posts
where user_id = 1 and created_at between '2026-01-01' and '2026-12-31';

-- tạo index phức hợp trên created_at và user_id
create index idx_created_at_user_id on posts(created_at, user_id);

-- kiểm tra lại kế hoạch thực thi
explain analyze
select post_id, content, created_at
from posts
where user_id = 1 and created_at between '2026-01-01' and '2026-12-31';

-- 3) tạo chỉ mục duy nhất (unique index)
-- kiểm tra trước khi tạo index
explain analyze
select user_id, username, email from users where email = 'an@gmail.com';

-- tạo unique index cho email
create unique index idx_email on users(email);

-- kiểm tra lại kế hoạch thực thi
explain analyze
select user_id, username, email from users where email = 'an@gmail.com';

-- 4) xóa các chỉ mục của bài 4
drop index idx_created_at_user_id on posts;
drop index idx_email on users;


-- =============================================================
-- b5 [bài tập 5] kết hợp index vào truy vấn
-- =============================================================

-- 2) tạo lại chỉ mục hometown
create index idx_hometown on users(hometown);

-- 3) truy vấn kết hợp: tìm user hà nội, join posts, sắp xếp và giới hạn 10 bản ghi
-- sử dụng explain analyze để kiểm tra
explain analyze
select u.username, p.post_id, p.content
from users u
join posts p on u.user_id = p.user_id
where u.hometown = 'hà nội'
order by u.username desc
limit 10;


-- =============================================================
-- b6 [bài tập 6] sử dụng view để tổ chức và tái sử dụng
-- =============================================================

-- 2) tạo view thống kê số lượng bài viết của từng user
create or replace view view_users_summary as
select u.user_id, u.username, count(p.post_id) as total_posts
from users u
left join posts p on u.user_id = p.user_id
group by u.user_id, u.username;

-- 3) truy vấn từ view lấy những người có trên 5 bài viết
select user_id, username, total_posts
from view_users_summary
where total_posts > 5;


-- =============================================================
-- b7 [bài tập 7] kết hợp truy vấn nâng cao cùng view
-- =============================================================

-- 2) tạo view xác định trạng thái active/inactive
create or replace view view_user_activity_status as
select 
    u.user_id, 
    u.username, 
    u.gender, 
    u.created_at,
    case 
        when count(p.post_id) > 0 or count(c.comment_id) > 0 then 'active'
        else 'inactive'
    end as status
from users u
left join posts p on u.user_id = p.user_id
left join comments c on u.user_id = c.user_id
group by u.user_id;

-- 3) kiểm tra kết quả view
select * from view_user_activity_status;

-- 4) thống kê số lượng người dùng theo trạng thái, sắp xếp giảm dần
select status, count(user_id) as user_count
from view_user_activity_status
group by status
order by user_count desc;


-- =============================================================
-- b8 [bài tập 8] áp dụng view, index trong truy vấn
-- =============================================================

-- 2) tạo index trên cột giới tính (gender)
create index idx_user_gender on users(gender);

-- 3) tạo view popular posts (thống kê like và comment)
create or replace view view_popular_posts as
select 
    p.post_id, 
    u.username, 
    p.content, 
    count(distinct l.like_id) as total_likes,
    count(distinct c.comment_id) as total_comments
from posts p
join users u on p.user_id = u.user_id
left join likes l on p.post_id = l.post_id
left join comments c on p.post_id = c.post_id
group by p.post_id;

-- 4) hiển thị thông tin từ view
select * from view_popular_posts;

-- 5) lọc bài viết có tổng tương tác > 10 và sắp xếp giảm dần
select *, (total_likes + total_comments) as total_interaction
from view_popular_posts
where (total_likes + total_comments) > 10
order by total_interaction desc;
