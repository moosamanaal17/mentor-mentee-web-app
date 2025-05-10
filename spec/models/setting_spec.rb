RSpec.describe Application do
  describe ".get" do
    context "when the setting does not exist" do
      it "returns nil" do
        expect(Setting.get("nont_key")).to be_nil
      end
    end

    context "when the setting exists" do
      it "returns the correct value" do
        Setting.create(key: "key", value: "4")
        expect(Setting.get("key").to_i).to eq(4)
      end
    end
  end

  describe ".set" do
    context "when the setting does not exist" do
      it "creates a new setting" do
        Setting.set("new_setting", "4")

        expect(Setting.get("new_setting").to_i).to eq(4)
      end
    end

    context "when the setting already exists" do
      it "updates the existing value" do
        Setting.create(key: "key", value: "4")
        Setting.set("key", "8")

        expect(Setting.get("key").to_i).to eq(8)
      end
    end
  end
end