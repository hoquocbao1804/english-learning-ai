package com.hoquocbao.englishlearningai.controller;

import com.hoquocbao.englishlearningai.dto.DocumentChatRequest;
import com.hoquocbao.englishlearningai.dto.DocumentDto;
import com.hoquocbao.englishlearningai.dto.RenameDocumentRequest;
import com.hoquocbao.englishlearningai.entity.User;
import com.hoquocbao.englishlearningai.service.DocumentService;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/documents")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class DocumentController {
    private final DocumentService documentService;

    @GetMapping("/personal")
    public Map<String, Object> listPersonal(Authentication authentication) {
        User user = currentUser(authentication);
        List<DocumentDto> documents = documentService.listPersonalDocuments(user);
        return Map.of("success", true, "documents", documents);
    }

    @PostMapping(value = "/personal/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public Map<String, Object> uploadPersonal(@RequestParam("file") MultipartFile file,
                                              Authentication authentication) throws Exception {
        DocumentDto dto = documentService.uploadPersonal(file, currentUser(authentication));
        return Map.of("success", true, "message", "Upload tài liệu cá nhân thành công.", "document", dto);
    }

    @PostMapping("/personal/{id}/reprocess")
    public Map<String, Object> reprocessPersonal(@PathVariable Long id,
                                                  Authentication authentication) throws Exception {
        DocumentDto dto = documentService.reprocessPersonal(id, currentUser(authentication));
        return Map.of("success", true, "message", "Đã trích xuất và lập chỉ mục AI lại tài liệu.", "document", dto);
    }

    @PutMapping("/personal/{id}")
    public Map<String, Object> renamePersonal(@PathVariable Long id,
                                              @RequestBody RenameDocumentRequest request,
                                              Authentication authentication) {
        DocumentDto dto = documentService.renamePersonal(id, currentUser(authentication), request.getTitle());
        return Map.of("success", true, "message", "Đổi tên tài liệu cá nhân thành công.", "document", dto);
    }

    @DeleteMapping("/personal/{id}")
    public Map<String, Object> deletePersonal(@PathVariable Long id,
                                              Authentication authentication) throws Exception {
        documentService.deletePersonal(id, currentUser(authentication));
        return Map.of("success", true, "message", "Đã xóa tài liệu cá nhân.");
    }

    @GetMapping("/personal/{id}/download")
    public ResponseEntity<Resource> downloadPersonal(@PathVariable Long id,
                                                     Authentication authentication) throws Exception {
        DocumentService.PersonalDownload download = documentService.downloadPersonal(id, currentUser(authentication));
        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + download.fileName() + "\"")
                .body(download.resource());
    }

    @PostMapping("/personal/{id}/chat")
    public Map<String, Object> chatPersonal(@PathVariable Long id,
                                            @RequestBody DocumentChatRequest request,
                                            Authentication authentication) {
        return documentService.chatPersonal(id, currentUser(authentication), request.getMessage());
    }

    @GetMapping("/system")
    public Map<String, Object> listSystem() {
        return Map.of("success", true, "documents", documentService.listSystemDocuments());
    }

    @GetMapping("/system/{id}/download")
    public ResponseEntity<Resource> downloadSystem(@PathVariable Long id) throws Exception {
        DocumentService.SystemDownload download = documentService.downloadSystem(id);
        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + download.fileName() + "\"")
                .body(download.resource());
    }

    @PostMapping("/system/{id}/chat")
    public Map<String, Object> chatSystem(@PathVariable Long id,
                                          @RequestBody DocumentChatRequest request,
                                          Authentication authentication) {
        return documentService.chatSystem(id, currentUser(authentication), request.getMessage());
    }

    @PostMapping(value = "/system/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public Map<String, Object> uploadSystem(@RequestParam("file") MultipartFile file,
                                            @RequestParam(required = false) String title,
                                            @RequestParam(required = false) String learningLevel,
                                            Authentication authentication) throws Exception {
        DocumentDto dto = documentService.uploadSystem(file, title, learningLevel, currentUser(authentication));
        return Map.of("success", true, "message", "Upload tài liệu hệ thống thành công.", "document", dto);
    }

    @PutMapping("/system/{id}")
    public Map<String, Object> renameSystem(@PathVariable Long id,
                                            @RequestBody RenameDocumentRequest request,
                                            Authentication authentication) {
        DocumentDto dto = documentService.renameSystem(id, request.getTitle(), currentUser(authentication));
        return Map.of("success", true, "message", "Đổi tên tài liệu hệ thống thành công.", "document", dto);
    }

    @DeleteMapping("/system/{id}")
    public Map<String, Object> deleteSystem(@PathVariable Long id,
                                            Authentication authentication) throws Exception {
        documentService.deleteSystem(id, currentUser(authentication));
        return Map.of("success", true, "message", "Đã xóa tài liệu hệ thống.");
    }

    private User currentUser(Authentication authentication) {
        if (authentication == null || !(authentication.getPrincipal() instanceof User user)) {
            throw new IllegalArgumentException("Bạn cần đăng nhập.");
        }
        return user;
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<Map<String, Object>> handle(Exception ex) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("success", false);
        body.put("message", ex.getMessage());
        return ResponseEntity.badRequest().body(body);
    }
}
