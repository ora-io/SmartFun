//
//  TweetCell.swift
//  SmartFun
//
//  Created by Kevin Wang on 2025-07-27.
//

import UIKit
import SkeletonView
import Kingfisher

class TweetCell: UITableViewCell {
    var avatarIV: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.isSkeletonable = true
        iv.layer.cornerRadius = 25.0
        iv.layer.masksToBounds = true
        return iv
    }()
    
    var userLabel: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appFont(size: 15, weight: .bold)
        l.isSkeletonable = true
        return l
    }()
    
    var authorLabel: UILabel = {
        let l = UILabel()
        l.textColor = .secondaryLabel
        l.font = UIFont.appFont(size: 15)
        l.isSkeletonable = true
        return l
    }()
    
    var contentLabel: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appFont(size: 15)
        l.isSkeletonable = true
        l.numberOfLines = 0
        return l
    }()
    
    var contentIV: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.clipsToBounds = true
        iv.isSkeletonable = true
        return iv
    }()
    
    var timeLabel: UILabel = {
        let l = UILabel()
        l.textColor = .secondaryLabel
        l.font = UIFont.appFont(size: 15)
        l.isSkeletonable = true
        return l
    }()
    
    var moreButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.titleLabel?.font = UIFont.appFont(size: 14, weight: .bold)
        btn.setTitleColor(.label, for: .normal)
        btn.setTitle("Read more on X".localized(), for: .normal)
        btn.layer.cornerRadius = 4.0
        btn.isSkeletonable = true
        return btn
    }()
    
    private var currentImageURL: String?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    private func commonInit() {
        isSkeletonable = true
        contentView.isSkeletonable = true
        
        contentView.addSubview(avatarIV)
        avatarIV.snp.makeConstraints { make in
            make.width.height.equalTo(50)
            make.top.equalToSuperview().offset(20)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
        }
        
        contentView.addSubview(userLabel)
        userLabel.snp.makeConstraints { make in
            make.height.equalTo(20)
            make.top.equalToSuperview().offset(10 + 5)
            make.left.equalTo(avatarIV.snp.right).offset(5)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
        }
        
        contentView.addSubview(authorLabel)
        authorLabel.snp.makeConstraints { make in
            make.height.equalTo(20)
            make.top.equalTo(userLabel.snp.bottom)
            make.left.equalTo(avatarIV.snp.right).offset(5)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
        }
        
        contentView.addSubview(contentLabel)
        contentLabel.snp.makeConstraints { make in
            make.top.equalTo(avatarIV.snp.bottom).offset(20)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
//            make.bottom.equalTo(timeLabel.snp.top).offset(-10)
        }
        
        contentView.addSubview(contentIV)
        contentIV.snp.makeConstraints { make in
            make.top.equalTo(contentLabel.snp.bottom).offset(10)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
//            make.bottom.equalTo(timeLabel.snp.top).offset(-10)
        }
        
        contentView.addSubview(timeLabel)
        timeLabel.snp.makeConstraints { make in
            make.top.equalTo(contentIV.snp.bottom).offset(10)
            make.left.equalToSuperview().offset(UIConstants.marginLeft)
            make.right.equalToSuperview().offset(-UIConstants.marginLeft)
            make.height.equalTo(20)
            
        }
        
        contentView.addSubview(moreButton)
        moreButton.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
            make.top.equalTo(timeLabel.snp.bottom).offset(15)
            make.height.equalTo(30)
            make.bottom.equalToSuperview().offset(-20) // ✅ 最重要的一行：贴住底部
        }
    }
    
    func updateData(with data: GlobalNewsModel) {
        
        if let tmp = data.avatar, let url = URL(string: tmp) {
            avatarIV.kf.setImage(with: url)
        }
        userLabel.text = data.user
        authorLabel.text = "@\(data.author ?? "")"
        let content = data.content?.replacingOccurrences(of: "\\n", with: "\n")
        contentLabel.text = content
        
        if let arr = data.media_urls, let urlStr = arr.first
//            , urlStr != currentImageURL
        {
            currentImageURL = urlStr
            if let url = URL(string: currentImageURL!) {
                contentIV.kf.setImage(with: url) { result in
                    switch result {
                    case .success(let value):
                        let image = value.image
                        let aspectRatio = image.size.height / image.size.width
                        self.contentIV.snp.remakeConstraints { make in
                            make.top.equalTo(self.contentLabel.snp.bottom).offset(10)
                            make.left.right.equalToSuperview().inset(UIConstants.marginLeft)
                            make.height.equalTo(self.contentIV.snp.width).multipliedBy(aspectRatio)
                        }
                        self.forceCellLayoutUpdate()
                    case .failure:
                        // 图片加载失败时设置默认高度或隐藏
                        self.contentIV.snp.remakeConstraints { make in
                            make.top.equalTo(self.contentLabel.snp.bottom).offset(0)
                            make.height.equalTo(0)
                        }
                        self.forceCellLayoutUpdate()
                    }
                }
            } else {
                contentIV.image = nil
                self.contentIV.snp.remakeConstraints { make in
                    make.top.equalTo(self.contentLabel.snp.bottom).offset(0)
                    make.height.equalTo(0)
                }
                self.forceCellLayoutUpdate()
            }
            
        } else {
            contentIV.image = nil
            self.contentIV.snp.remakeConstraints { make in
                make.top.equalTo(self.contentLabel.snp.bottom).offset(0)
                make.height.equalTo(0)
            }
            self.forceCellLayoutUpdate()
        }
        
        if let seconds = data.published_at?.seconds {
            timeLabel.text = formatTimestamp(TimeInterval(seconds))
        }
        
        moreButton.layer.borderWidth = 1.0
        moreButton.layer.borderColor = UIColor.label.cgColor
    }
    
    func formatTimestamp(_ seconds: TimeInterval) -> String {
        let date = Date(timeIntervalSince1970: seconds)
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX") // 避免系统语言影响
        formatter.dateFormat = "h:mm a · MMM d, yyyy"
        return formatter.string(from: date)
    }
    
    private func forceCellLayoutUpdate() {
        // 延迟执行是为了保证 layout 修改已提交
        DispatchQueue.main.async {
            if let tableView = self.findParentTableView() {
                tableView.beginUpdates()
                tableView.endUpdates()
            }
        }
    }
    
    private func findParentTableView() -> UITableView? {
        var view = self.superview
        while view != nil && !(view is UITableView) {
            view = view?.superview
        }
        return view as? UITableView
    }
}


class TweetTokenView: UIView {
    static let height: CGFloat = 20
    
    var mcapLabel: UILabel = {
        let l = UILabel()
        l.textColor = .secondaryLabel
        l.font = UIFont.appFont(size: 17)
        return l
    }()
    
    var priceLabel: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appFont(size: 20, weight: .bold)
        return l
    }()
    
    var changeLabel: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appFont(size: 16, weight: .bold)
        return l
    }()
    
    var nameLabel: UILabel = {
        let l = UILabel()
        l.textColor = .label
        l.font = UIFont.appFont(size: 20, weight: .bold)
        return l
    }()
    
    var symbolLabel: UILabel = {
        let l = UILabel()
        l.textColor = .secondaryLabel
        l.font = UIFont.appFont(size: 20)
        return l
    }()
    
}
