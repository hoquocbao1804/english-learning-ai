package com.hoquocbao.englishlearningai.service;

import com.hoquocbao.englishlearningai.entity.Notification;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.repository.NotificationRepository;
import com.hoquocbao.englishlearningai.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class NotificationService {
    private final NotificationRepository notificationRepository;
    private final UserRepository userRepository;

    @Transactional(readOnly = true)
    public List<NotificationView> list(User user, boolean unreadOnly) {
        requireUser(user);
        List<Notification> items = unreadOnly
                ? notificationRepository.findByUserIdAndReadFalseOrderByCreatedAtDesc(user.getId())
                : notificationRepository.findTop20ByUserIdOrderByCreatedAtDesc(user.getId());
        return items.stream().map(NotificationView::from).toList();
    }

    @Transactional(readOnly = true)
    public long unreadCount(User user) {
        requireUser(user);
        return notificationRepository.countByUserIdAndReadFalse(user.getId());
    }

    @Transactional
    public NotificationView markRead(User user, Long id) {
        Notification notification = owned(user, id);
        notification.setRead(true);
        return NotificationView.from(notificationRepository.save(notification));
    }

    @Transactional
    public int markAllRead(User user) {
        requireUser(user);
        List<Notification> unread = notificationRepository.findByUserIdAndReadFalseOrderByCreatedAtDesc(user.getId());
        unread.forEach(item -> item.setRead(true));
        notificationRepository.saveAll(unread);
        return unread.size();
    }

    @Transactional
    public void delete(User user, Long id) {
        notificationRepository.delete(owned(user, id));
    }

    @Transactional
    public Notification createForUser(User user, String title, String message) {
        requireUser(user);
        return notificationRepository.save(Notification.builder()
                .user(user)
                .title(requireText(title, "Tiêu đề"))
                .message(requireText(message, "Nội dung"))
                .read(false)
                .createdAt(LocalDateTime.now())
                .build());
    }

    @Transactional
    public NotificationView createForUserId(Long userId, String title, String message) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy user"));
        return NotificationView.from(createForUser(user, title, message));
    }

    @Transactional
    public int broadcast(String title, String message) {
        String normalizedTitle = requireText(title, "Tiêu đề");
        String normalizedMessage = requireText(message, "Nội dung");
        List<User> activeUsers = userRepository.findAll().stream()
                .filter(user -> "ACTIVE".equalsIgnoreCase(user.getStatus()))
                .toList();
        List<Notification> notifications = activeUsers.stream()
                .map(user -> Notification.builder()
                        .user(user)
                        .title(normalizedTitle)
                        .message(normalizedMessage)
                        .read(false)
                        .createdAt(LocalDateTime.now())
                        .build())
                .toList();
        notificationRepository.saveAll(notifications);
        return notifications.size();
    }

    private Notification owned(User user, Long id) {
        requireUser(user);
        if (id == null) throw new IllegalArgumentException("Thiếu notification id");
        return notificationRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy thông báo hoặc bạn không có quyền truy cập"));
    }

    private void requireUser(User user) {
        if (user == null || user.getId() == null) throw new IllegalArgumentException("Bạn chưa đăng nhập");
    }

    private String requireText(String value, String field) {
        if (value == null || value.trim().isEmpty()) throw new IllegalArgumentException(field + " không được để trống");
        return value.trim();
    }

    public record NotificationView(Long id, String title, String message, boolean read, LocalDateTime createdAt) {
        static NotificationView from(Notification notification) {
            return new NotificationView(
                    notification.getId(),
                    notification.getTitle(),
                    notification.getMessage(),
                    Boolean.TRUE.equals(notification.getRead()),
                    notification.getCreatedAt()
            );
        }
    }
}
