/* ================================================================
bài tập: social network – view & index (mysql)
================================================================
*/

-- phần a – view (khung nhìn)

-- câu 1. view hồ sơ người dùng công khai (ẩn số điện thoại)
-- mục đích: bảo mật thông tin cá nhân.
create or replace view v_public_user_profiles as
select 
    username, 
    email, 
    created_at
from users;

-- câu 2. view news feed bài viết công khai
-- mục đích: gộp dữ liệu từ nhiều bảng để dễ truy vấn.
create or replace view v_public_news_feed as
select 
    u.username as author_name,
    p.content,
    p.created_at,
    (select count(*) from likes l where l.post_id = p.id) as total_likes
from posts p
join users u on p.user_id = u.id
where p.privacy = 'public';

-- câu 3. view có check option
-- mục đích: chỉ cho phép thêm/sửa bài viết nếu trạng thái là công khai.
create or replace view v_public_posts_secure as
select id, user_id, content, privacy, created_at
from posts
where privacy = 'public'
with check option;

/* kiểm tra: 
   - insert vào view này với privacy = 'private' sẽ bị lỗi.
*/


-- phần b – index (chỉ mục)

-- câu 4. phân tích truy vấn news feed
explain select * from posts 
where privacy = 'public' 
order by created_at desc;

/* nhận xét:
   - cột 'type' thường là 'all', nghĩa là quét toàn bộ bảng (chậm).
   - 'extra' có 'using filesort', tốn tài nguyên để sắp xếp ngày đăng.
*/

-- câu 5. tạo index tối ưu
-- index hỗ trợ cả lọc (where) và sắp xếp (order by)
create index idx_privacy_created_at on posts(privacy, created_at);

-- index hỗ trợ tìm bài viết theo người dùng nhanh hơn
create index idx_user_id on posts(user_id);

-- kiểm tra lại hiệu năng
explain select * from posts 
where privacy = 'public' 
order by created_at desc;

/* kết quả sau khi tạo index:
   - 'type' chuyển sang 'ref' hoặc 'range' (nhanh hơn).
   - 'extra' không còn 'using filesort' vì index đã sắp xếp sẵn.
*/

-- câu 6. phân tích hạn chế của index

/*
1. khi nào không nên tạo index?
   - khi bảng quá ít dữ liệu.
   - khi cột có quá nhiều giá trị trùng lặp (ví dụ: cột giới tính).

2. vì sao không nên index cột nội dung bài viết?
   - vì dung lượng văn bản rất lớn, làm chỉ mục phình to và tốn bộ nhớ.
   - thay vào đó nên dùng fulltext index.

3. index ảnh hưởng thế nào đến insert / update?
   - làm chậm quá trình ghi dữ liệu vì mysql phải cập nhật lại cả bảng index.
*/